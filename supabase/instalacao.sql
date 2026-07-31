-- =====================================================================
--  NUPITEC — instalação do banco
--  Cole tudo isto no Supabase → SQL Editor → New query → Run.
--  Pode rodar mais de uma vez sem problema (é idempotente).
-- =====================================================================

-- ---------------------------------------------------------------------
-- 1. TABELA DE PRODUTOS
-- ---------------------------------------------------------------------
create table if not exists public.produtos (
  id            uuid primary key default gen_random_uuid(),
  slug          text not null unique,
  nome          text not null,
  descricao     text not null default '',
  preco_de      numeric(10,2) not null default 0,
  preco_por     numeric(10,2) not null,
  imagem        text not null default '',
  destaque      boolean not null default false,
  ativo         boolean not null default true,
  ordem         integer not null default 0,
  criado_em     timestamptz not null default now(),
  atualizado_em timestamptz not null default now()
);

create index if not exists produtos_ordem_idx on public.produtos (ordem, criado_em);
create index if not exists produtos_ativo_idx on public.produtos (ativo);

-- mantém "atualizado_em" sempre correto
create or replace function public.tocar_atualizado_em()
returns trigger language plpgsql as $$
begin
  new.atualizado_em = now();
  return new;
end $$;

drop trigger if exists produtos_atualizado_em on public.produtos;
create trigger produtos_atualizado_em
  before update on public.produtos
  for each row execute function public.tocar_atualizado_em();

-- ---------------------------------------------------------------------
-- 2. SEGURANÇA DOS PRODUTOS (Row Level Security)
--    Sem isto, a chave pública permitiria escrever no banco.
--    Com isto: visitante só LÊ produtos ativos; escrever exige login.
-- ---------------------------------------------------------------------
alter table public.produtos enable row level security;

drop policy if exists "visitante le produtos ativos"  on public.produtos;
drop policy if exists "logado le todos os produtos"   on public.produtos;
drop policy if exists "logado cria produto"           on public.produtos;
drop policy if exists "logado edita produto"          on public.produtos;
drop policy if exists "logado apaga produto"          on public.produtos;

create policy "visitante le produtos ativos"
  on public.produtos for select to anon
  using (ativo = true);

create policy "logado le todos os produtos"
  on public.produtos for select to authenticated
  using (true);

create policy "logado cria produto"
  on public.produtos for insert to authenticated
  with check (true);

create policy "logado edita produto"
  on public.produtos for update to authenticated
  using (true) with check (true);

create policy "logado apaga produto"
  on public.produtos for delete to authenticated
  using (true);

-- ---------------------------------------------------------------------
-- 3. FOTOS DOS PRODUTOS (Storage)
--    Bucket público para leitura; enviar/apagar exige login.
-- ---------------------------------------------------------------------
insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types)
values ('produtos', 'produtos', true, 5242880,
        array['image/jpeg','image/png','image/webp','image/svg+xml'])
on conflict (id) do update
  set public = true,
      file_size_limit = 5242880,
      allowed_mime_types = array['image/jpeg','image/png','image/webp','image/svg+xml'];

drop policy if exists "foto leitura publica" on storage.objects;
drop policy if exists "foto envio logado"    on storage.objects;
drop policy if exists "foto troca logado"    on storage.objects;
drop policy if exists "foto exclui logado"   on storage.objects;

create policy "foto leitura publica"
  on storage.objects for select to anon, authenticated
  using (bucket_id = 'produtos');

create policy "foto envio logado"
  on storage.objects for insert to authenticated
  with check (bucket_id = 'produtos');

create policy "foto troca logado"
  on storage.objects for update to authenticated
  using (bucket_id = 'produtos') with check (bucket_id = 'produtos');

create policy "foto exclui logado"
  on storage.objects for delete to authenticated
  using (bucket_id = 'produtos');

-- ---------------------------------------------------------------------
-- 4. MÉTRICAS REAIS (visitas e cliques de TODOS os visitantes)
--    O visitante só consegue INSERIR evento; ler o resumo exige login.
--    Se preferir não coletar nada, apague esta seção inteira.
-- ---------------------------------------------------------------------
create table if not exists public.eventos (
  id        bigserial primary key,
  tipo      text not null check (tipo in ('visita','compra')),
  produto   text,
  criado_em timestamptz not null default now()
);

create index if not exists eventos_data_idx on public.eventos (criado_em desc);

alter table public.eventos enable row level security;

drop policy if exists "visitante registra evento" on public.eventos;
drop policy if exists "logado le eventos"         on public.eventos;

create policy "visitante registra evento"
  on public.eventos for insert to anon, authenticated
  with check (tipo in ('visita','compra') and length(coalesce(produto,'')) <= 80);

create policy "logado le eventos"
  on public.eventos for select to authenticated
  using (true);

-- resumo pronto para o painel (só quem está logado consegue chamar)
create or replace function public.resumo_metricas()
returns json
language sql
security invoker
stable
as $$
  select json_build_object(
    'visitas',        (select count(*) from public.eventos where tipo = 'visita'),
    'visitas_hoje',   (select count(*) from public.eventos
                        where tipo = 'visita' and criado_em >= date_trunc('day', now())),
    'visitas_7dias',  (select count(*) from public.eventos
                        where tipo = 'visita' and criado_em >= now() - interval '7 days'),
    'cliques',        (select count(*) from public.eventos where tipo = 'compra'),
    'ultima_visita',  (select max(criado_em) from public.eventos where tipo = 'visita'),
    'por_produto',    coalesce((select json_agg(t) from (
                        select produto, count(*) as total
                          from public.eventos
                         where tipo = 'compra' and produto is not null
                         group by produto
                         order by count(*) desc
                         limit 30) t), '[]'::json)
  );
$$;

revoke all on function public.resumo_metricas() from anon;
grant execute on function public.resumo_metricas() to authenticated;

-- limpeza opcional: apaga eventos com mais de 1 ano (evita encher o plano grátis)
create or replace function public.limpar_eventos_antigos()
returns void language sql as $$
  delete from public.eventos where criado_em < now() - interval '365 days';
$$;

-- ---------------------------------------------------------------------
-- 5. CARGA INICIAL — os 4 produtos que já estavam no site
-- ---------------------------------------------------------------------
insert into public.produtos (slug, nome, descricao, preco_de, preco_por, imagem, destaque, ativo, ordem)
values
 ('balanca-audivel', 'Balança audível',
  'Uma balança sonora, prática e fácil de usar: anuncia o peso em voz alta, sem precisar enxergar o visor. Ideal para cozinha, laboratório e uso pessoal.',
  250, 99.99, 'assets/produtos/balanca.svg', true, true, 1),
 ('trena-audivel', 'Trena digital audível',
  'Medições com precisão e retorno sonoro para quem precisa de acessibilidade. Fala a distância medida na hora, com autonomia total.',
  250, 150, 'assets/produtos/trena.svg', false, true, 2),
 ('sensor-temperatura', 'Sensor de temperatura e umidade audível',
  'Leitura de temperatura e umidade com aviso sonoro, para um acompanhamento mais acessível e confortável do ambiente.',
  150, 100, 'assets/produtos/temperatura.svg', false, true, 3),
 ('sensor-oxigenio', 'Sensor de oxigênio dissolvido audível',
  'Monitoramento de oxigênio dissolvido na água com leitura sonora. Feito para laboratórios, aquicultura e pesquisa acessível.',
  250, 149.99, 'assets/produtos/oxigenio.svg', false, true, 4)
on conflict (slug) do nothing;

-- =====================================================================
--  DEPOIS DE RODAR ISTO, FALTAM 2 PASSOS NO PAINEL DO SUPABASE:
--
--  1) Authentication → Sign In / Providers → DESLIGUE "Allow new users
--     to sign up". Sem isso, qualquer pessoa cria conta e vira admin.
--
--  2) Authentication → Users → "Add user" para cada pessoa da Nupitec
--     (e-mail + senha). São essas as contas que entram no painel.
-- =====================================================================
