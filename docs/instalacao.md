# Guia de instalação e uso

Escrito para quem não é programador. Se você seguir na ordem, leva uns 20 minutos.

O site tem duas partes:

- **Os arquivos** — vão para o Netlify (ou Vercel), que é quem entrega a página.
- **O banco de dados** — fica no Supabase, e é onde moram os produtos e as contas do painel.

As duas são gratuitas.

---

## 1. Criar o banco (Supabase)

### 1.1 Criar o projeto

Entre em **supabase.com** → *New project*. Escolha a região **South America (São Paulo)**.
Ele vai pedir uma senha do banco — guarde num lugar seguro. Essa senha é do Postgres, e é
diferente das contas que vocês vão usar para entrar no painel.

### 1.2 Criar as tabelas e as regras

No menu lateral, abra **SQL Editor → New query**. Abra o arquivo `supabase/instalacao.sql`
deste projeto, copie tudo, cole na janela e clique em **Run**.

Isso cria:

- a tabela `produtos`, já com os 4 produtos atuais;
- as regras de segurança (visitante lê, só quem fez login escreve);
- o espaço de fotos, público para ver e restrito para enviar;
- a tabela de métricas e o resumo que o painel usa.

Pode rodar de novo depois sem medo — o script não duplica nada.

### 1.3 Fechar o cadastro público ⚠️

**Authentication → Sign In / Providers** → desligue **"Allow new users to sign up"**.

Não pule este passo. Sem ele, qualquer pessoa na internet cria uma conta e vira
administradora do site.

### 1.4 Criar as contas da equipe

**Authentication → Users → Add user** → e-mail e senha para cada pessoa.

São essas as contas que entram no painel. Cada pessoa tem a sua — se alguém sair da equipe,
é só apagar a conta dela, sem mexer nas outras.

### 1.5 Pegar as duas chaves

**Project Settings → API**. Copie:

- **Project URL**
- a chave **anon** (também chamada de *public*)

---

## 2. Ligar o site ao banco

Abra o arquivo `config.js` num editor de texto e cole as duas coisas:

```js
window.NUPITEC_CONFIG = {
  supabaseUrl: 'https://xxxxxxxx.supabase.co',
  supabaseAnonKey: 'eyJhbGciOi...',
  ...
};
```

Salve.

### Essa chave pode ficar visível?

Sim. A chave `anon` é pública por natureza — ela só diz "sou um visitante". Quem protege os
dados são as regras de Row Level Security que o SQL criou: visitante lê, só quem fez login
escreve. Mesmo copiando a chave do código-fonte, ninguém consegue alterar nada.

**Nunca** coloque a chave `service_role` em nenhum arquivo do site. Essa ignora todas as
regras de segurança.

---

## 3. Publicar (Netlify)

1. Entre em **app.netlify.com** e crie uma conta grátis (dá para entrar com o Google).
2. **Add new site → Deploy manually**.
3. **Arraste a pasta do projeto inteira** para a área indicada.
4. Em **Site configuration → Change site name**, troque para `nupitec`
   → o site fica em `https://nupitec.netlify.app`.

> **Vercel** funciona igual: `vercel.com/new` → arraste a pasta. Netlify é um pouco mais
> simples para quem vai só arrastar arquivos.

Sempre que trocar algo nos arquivos, é só arrastar a pasta de novo.

### Domínio próprio

Se um dia comprarem `nupitec.com.br`: **Domain management → Add a domain**.
O certificado HTTPS o Netlify emite sozinho, de graça.

---

## 4. Usar o painel

Endereço: **`seu-site.netlify.app/admin.html`**

Entre com o e-mail e a senha criados no passo 1.4. Tem "Esqueci minha senha", que envia um
link por e-mail.

### O que dá para fazer

| | |
|---|---|
| **Novo produto** | Nome, descrição, preço e foto |
| **Promoção** | Preencha os dois preços — o "−60%" aparece sozinho no site |
| **Foto** | Escolha do computador; ela é reduzida e enviada automaticamente |
| **Mais vendido** | Coloca um selo no card |
| **Ocultar** | Tira do site sem apagar o cadastro |
| **↑ ↓** | Muda a ordem em que aparecem |
| **Baixar backup** | Salva o catálogo num arquivo |
| **Restaurar backup** | Regrava os produtos a partir de um arquivo salvo |

O que você salvar aparece no site **na mesma hora**. Não precisa enviar arquivo nenhum.

### Estatísticas

Visitas e cliques em "Comprar", de todos os visitantes, com o total dos últimos 7 dias e
o ranking por produto. Para desligar a coleta, mude `metricas: false` no `config.js`.

---

## 5. Quando o site mostra "Em manutenção"

Acontece se o banco não responder, se não houver nenhum produto visível, ou se o
`config.js` estiver vazio. O aviso mostra WhatsApp e telefone bem visíveis, para não
perder contato enquanto isso.

**Causa mais comum:** o plano grátis do Supabase pausa projetos que ficam 7 dias sem
nenhum acesso. É só entrar no painel do Supabase e clicar em reativar. Na prática, qualquer
visita ao site já conta como acesso, então é difícil chegar lá.

Dá para escolher o comportamento no `config.js`:

- `manutencao: 'secao'` — só a área de produtos vira aviso; "Sobre" e "Contato" continuam
  no ar (recomendado)
- `manutencao: 'pagina'` — o site inteiro vira a página de manutenção

---

## 6. Coisas fáceis de trocar

| O quê | Onde |
|---|---|
| WhatsApp | `config.js`, campo `whatsapp` |
| E-mail, endereço, horários | `index.html`, seção "CONTATO" |
| Textos do "Sobre" e da equipe | `index.html`, seção "SOBRE" |
| Cor da marca | `index.html`, variável `--roxo` no topo do CSS |
| Coleta de métricas | `config.js`, `metricas` |
| Comportamento em manutenção | `config.js`, `manutencao` |

---

## 7. Problemas comuns

**"Abri o index.html e só aparece manutenção"**
Normal. O navegador bloqueia chamadas de rede em arquivos abertos direto do computador.
Use o endereço publicado, ou rode um servidor local (`python3 -m http.server 8080`).

**"O painel diz que não foi configurado"**
O `config.js` está vazio, ou foi salvo sem as chaves. Confira o passo 2.

**"E-mail ou senha incorretos"**
A conta precisa ter sido criada em Authentication → Users. Se acabou de criar e ela pede
confirmação, confirme pelo e-mail ou marque "Auto Confirm User" ao criar.

**"Não consegui ler as métricas"**
A seção 4 do `instalacao.sql` não foi executada. Rode o script inteiro de novo.

**"Salvei um produto e o site não mudou"**
Recarregue segurando Shift (força ignorar o cache). Se persistir, veja se o produto está
marcado como visível.

---

## 8. Recomendações

- **Fotos reais dos produtos.** As ilustrações são bonitas mas genéricas — uma foto de
  verdade vende muito mais, e já dá para subir pelo painel.
- **Backup mensal.** Clicar em "Baixar backup" e guardar o arquivo leva 5 segundos.
- **Instagram.** O link já está no site; vale publicar alguns posts antes de divulgar.
