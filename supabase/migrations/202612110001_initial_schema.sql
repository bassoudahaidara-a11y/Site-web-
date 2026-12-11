-- Schéma initial WhatsApp Bassouda — exécuter dans Supabase SQL Editor.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  display_name text not null default 'Utilisateur',
  avatar_path text,
  bio text not null default '',
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);


create or replace function public.handle_new_user()
returns trigger language plpgsql security definer set search_path=public
as $
begin
  insert into public.profiles(id,display_name)
  values(new.id,coalesce(nullif(new.raw_user_meta_data->>'display_name',''),'Utilisateur'))
  on conflict (id) do nothing;
  return new;
end;
$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users
for each row execute procedure public.handle_new_user();

create table if not exists public.conversations (
  id uuid primary key default gen_random_uuid(),
  title text,
  is_group boolean not null default false,
  created_by uuid not null references auth.users(id) on delete restrict,
  created_at timestamptz not null default now()
);

create table if not exists public.conversation_members (
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  role text not null default 'member' check (role in ('owner','admin','member')),
  joined_at timestamptz not null default now(),
  primary key (conversation_id,user_id)
);

create table if not exists public.messages (
  id uuid primary key default gen_random_uuid(),
  conversation_id uuid not null references public.conversations(id) on delete cascade,
  sender_id uuid not null references auth.users(id) on delete cascade,
  body text not null default '',
  media_path text,
  created_at timestamptz not null default now(),
  edited_at timestamptz,
  deleted_at timestamptz,
  constraint messages_body_or_media check (length(body) <= 10000)
);
create index if not exists messages_conversation_created_idx on public.messages(conversation_id,created_at desc);
create index if not exists conversation_members_user_idx on public.conversation_members(user_id,conversation_id);

create or replace function public.is_conversation_member(target uuid)
returns boolean language sql stable security definer set search_path=public
as $$ select exists(select 1 from public.conversation_members cm where cm.conversation_id=target and cm.user_id=auth.uid()); $$;
revoke all on function public.is_conversation_member(uuid) from public;
grant execute on function public.is_conversation_member(uuid) to authenticated;

alter table public.profiles enable row level security;
alter table public.conversations enable row level security;
alter table public.conversation_members enable row level security;
alter table public.messages enable row level security;

drop policy if exists "profiles readable by authenticated" on public.profiles;
create policy "profiles readable by authenticated" on public.profiles for select to authenticated using (true);
drop policy if exists "users insert own profile" on public.profiles;
create policy "users insert own profile" on public.profiles for insert to authenticated with check (id=auth.uid());
drop policy if exists "users update own profile" on public.profiles;
create policy "users update own profile" on public.profiles for update to authenticated using (id=auth.uid()) with check (id=auth.uid());

drop policy if exists "members see conversations" on public.conversations;
create policy "members see conversations" on public.conversations for select to authenticated using (public.is_conversation_member(id));
drop policy if exists "authenticated create conversation" on public.conversations;
create policy "authenticated create conversation" on public.conversations for insert to authenticated with check (created_by=auth.uid());
drop policy if exists "members see member list" on public.conversation_members;
create policy "members see member list" on public.conversation_members for select to authenticated using (public.is_conversation_member(conversation_id));
drop policy if exists "creator adds first member" on public.conversation_members;
create policy "creator adds first member" on public.conversation_members for insert to authenticated with check (user_id=auth.uid() or exists(select 1 from public.conversations c where c.id=conversation_id and c.created_by=auth.uid()));
drop policy if exists "members read messages" on public.messages;
create policy "members read messages" on public.messages for select to authenticated using (public.is_conversation_member(conversation_id));
drop policy if exists "members send as self" on public.messages;
create policy "members send as self" on public.messages for insert to authenticated with check (sender_id=auth.uid() and public.is_conversation_member(conversation_id));
drop policy if exists "authors edit own messages" on public.messages;
create policy "authors edit own messages" on public.messages for update to authenticated using (sender_id=auth.uid() and public.is_conversation_member(conversation_id)) with check (sender_id=auth.uid() and public.is_conversation_member(conversation_id));

insert into storage.buckets (id,name,public,file_size_limit,allowed_mime_types)
values ('chat-media','chat-media',false,10485760,array['image/jpeg','image/png','image/webp','image/gif','video/mp4','audio/webm','audio/ogg','application/pdf','text/plain'])
on conflict (id) do nothing;
drop policy if exists "conversation members read media" on storage.objects;
create policy "conversation members read media" on storage.objects for select to authenticated using (bucket_id='chat-media' and public.is_conversation_member((storage.foldername(name))[1]::uuid));
drop policy if exists "conversation members upload media" on storage.objects;
create policy "conversation members upload media" on storage.objects for insert to authenticated with check (bucket_id='chat-media' and public.is_conversation_member((storage.foldername(name))[1]::uuid) and owner_id=auth.uid()::text);

-- Les notifications, statuts, appels WebRTC et le chiffrement E2E exigent des étapes supplémentaires.
