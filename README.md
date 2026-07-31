<div align="center">

<img src="assets/marca/logo-roxo.png" alt="Nupitec" width="380">

### Tecnologia que inclui, autonomia que transforma.

Site institucional e loja da **Nupitec** — instrumentos de medida audíveis para
pessoas com deficiência visual, desenvolvidos na Fábrica de Inovação do IFMA – Maracanã.

<p>
<img src="https://img.shields.io/badge/HTML%20%2B%20CSS%20%2B%20JS-sem%20framework-5706F7?style=flat-square" alt="Sem framework">
<img src="https://img.shields.io/badge/backend-Supabase-3ECF8E?style=flat-square" alt="Supabase">
<img src="https://img.shields.io/badge/acessibilidade-WCAG%20AA-0F7A3D?style=flat-square" alt="WCAG AA">
<img src="https://img.shields.io/badge/licen%C3%A7a-MIT-4A4260?style=flat-square" alt="MIT">
</p>

</div>

---

## Sobre

Um site estático com painel de administração, feito para uma equipe **não técnica**
publicar e editar os próprios produtos sem depender de ninguém.

Como o público da Nupitec são pessoas com deficiência visual, a acessibilidade não é um
acréscimo: é o eixo do projeto. Leitura em voz alta, controle de tamanho de letra, alto
contraste e navegação por teclado vêm de fábrica.

> **Sem framework, sem build, sem `node_modules`.** Três arquivos e uma pasta de imagens.
> Clone, abra e leia — dá para entender o projeto inteiro em quinze minutos.

## Funcionalidades

**Para quem visita**

- Catálogo com preço promocional e cálculo automático do desconto
- Compra pelo WhatsApp, com mensagem já preenchida com o nome do produto
- Botão "ouvir" em cada produto: lê nome, descrição e preço em voz alta
- Botão flutuante de acessibilidade no celular; barra fixa no computador
- Tamanho da letra até 150%, alto contraste e preferências que ficam salvas

**Para quem administra**

- Login por conta individual, com recuperação de senha por e-mail
- Criar, editar, ocultar, reordenar e excluir produtos
- Envio de fotos com redimensionamento automático no navegador
- Estatísticas reais de visitas e cliques em "Comprar"
- Backup e restauração do catálogo em JSON
- Publicação instantânea: salvou, está no ar

## Arquitetura

```
Navegador  ──►  Netlify (arquivos estáticos)
     │
     └──────►  Supabase
                 ├── Postgres + Row Level Security   → produtos e métricas
                 ├── Auth                            → contas do painel
                 └── Storage                         → fotos dos produtos
```

O front-end fala direto com a API REST do Supabase (PostgREST), sem servidor intermediário
e sem SDK. Toda a segurança mora no banco, em políticas de RLS.

### Uma decisão importante: sem cópia local dos dados

O site **não guarda nenhum produto** nem qualquer senha nos seus arquivos. Se o banco não
responder, ele mostra um aviso de manutenção com WhatsApp e telefone em destaque, em vez de
exibir dados desatualizados.

Isso foi deliberado. A versão anterior tinha um `dados.json` como rede de segurança e uma
senha no `admin.html` para quando o banco estivesse fora — o que significava que uma queda
do banco virava uma janela para o painel. A rede de segurança agora vive no botão
"Baixar backup", fora do servidor.

## Como rodar

O projeto não tem etapa de build. Como o site busca dados por rede, ele precisa ser servido
por HTTP — abrir o `index.html` com dois cliques mostra o aviso de manutenção.

```bash
git clone https://github.com/<usuario>/nupitec-site.git
cd nupitec-site
python3 -m http.server 8080     # ou: npx serve .
```

Abra `http://localhost:8080`. Para ver produtos de verdade, preencha o `config.js`
seguindo o **[guia de instalação](docs/instalacao.md)**.

## Publicar

1. **Supabase** — cole o [`supabase/instalacao.sql`](supabase/instalacao.sql) no SQL Editor,
   desligue o cadastro público e crie as contas da equipe
2. **`config.js`** — preencha `supabaseUrl` e `supabaseAnonKey`
3. **Netlify ou Vercel** — arraste a pasta, ou conecte este repositório

Passo a passo detalhado em **[docs/instalacao.md](docs/instalacao.md)**.

## Estrutura

```
.
├── index.html                  # o site
├── admin.html                  # o painel (login pelo Supabase)
├── config.js                   # chaves e preferências
├── assets/
│   ├── marca/                  # logos
│   ├── icones/                 # favicon
│   ├── produtos/               # ilustrações padrão (SVG)
│   └── social/                 # imagem de compartilhamento
├── supabase/
│   └── instalacao.sql          # tabelas, RLS, storage e métricas
├── docs/
│   ├── instalacao.md           # guia completo, para quem não é técnico
│   ├── acessibilidade.md       # o que foi feito e como testar
│   └── marca-original/         # arquivos originais da logo
├── netlify.toml, _headers      # cabeçalhos e cache
└── robots.txt
```

## Segurança

| | |
|---|---|
| Senha no código | Nenhuma. A autenticação é do Supabase, com hash no servidor |
| Chave no `config.js` | É a `anon`, pública por natureza — só identifica um visitante |
| Escrita no banco | Recusada sem sessão válida (`401`), garantida por RLS |
| Leitura pública | Só produtos com `ativo = true` |
| Métricas | Visitante insere evento; ler o resumo exige login |
| `service_role` | Nunca aparece no repositório nem no site |

⚠️ Ao instalar, **desligue "Allow new users to sign up"** no Supabase. Sem isso, qualquer
pessoa cria conta e vira administradora.

## Acessibilidade

- Contraste medido: **7,5:1** no roxo da marca sobre branco (WCAG AAA para texto grande, AA para corpo)
- Alvos de toque de no mínimo 48px
- `alt` em todas as imagens; texto exclusivo para leitor de tela nos preços
  (lê "De R$ 250,00, por R$ 99,99", não números soltos)
- Foco de teclado visível, link "pular para o conteúdo", landmarks semânticas
- `prefers-reduced-motion` respeitado

Detalhes e roteiro de teste em **[docs/acessibilidade.md](docs/acessibilidade.md)**.

## Licença

[MIT](LICENSE) para o código.

A marca, o nome e o logotipo da Nupitec pertencem à Nupitec e **não** estão cobertos pela
licença. Se for reaproveitar este projeto, troque o conteúdo de `assets/marca/`.

## Créditos

Feito para a equipe da Nupitec — Profª Drª Christiane Lima Ferreira Lemos,
Camilly Cristine Nunes da Silva e Eduardo Gomes.

<div align="center">
<sub>Instrumentos que falam. Autonomia que fica.</sub>
</div>
