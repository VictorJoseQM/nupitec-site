# Acessibilidade

O público da Nupitec são pessoas com deficiência visual. Um site que vende instrumentos
audíveis e não pode ser usado por quem não enxerga seria uma contradição — então a
acessibilidade foi tratada como requisito, não como acréscimo.

## Recursos para quem visita

| Recurso | Onde |
|---|---|
| **Ouvir a página** | Lê o conteúdo em voz alta com a voz do navegador, em pt-BR |
| **Ouvir produto** | Botão em cada card: nome, descrição e preço |
| **A− / A / A+** | Tamanho da letra de 90% a 150%, com a escolha salva |
| **Alto contraste** | Preto e branco com bordas fortes |
| **Botão flutuante** | No celular, um botão redondo fixo reúne tudo acima |

No computador os mesmos comandos ficam numa barra fixa no topo. As duas interfaces
compartilham o mesmo estado: trocar no celular e abrir depois no computador mantém a
preferência.

## Decisões técnicas

**Contraste medido, não estimado.** Cada par de cores foi calculado pela fórmula da WCAG:

| Combinação | Razão | Nível |
|---|---|---|
| Texto principal `#130A2B` sobre branco | 19,0:1 | AAA |
| Texto secundário `#4A4260` sobre branco | 9,4:1 | AAA |
| Roxo da marca `#5706F7` sobre branco | 7,6:1 | AAA |
| Branco sobre o roxo (botões) | 7,6:1 | AAA |
| Faixa de manutenção | 5,9:1 | AA |

**Preço lido por extenso.** Um leitor de tela encontrando `R$ 250,00  R$ 99,99` lê dois
números soltos. Há texto exclusivo para leitor de tela que transforma isso em
"De R$ 250,00, por R$ 99,99".

**Alvos de toque de 48px ou mais.** Inclusive o botão de áudio de cada produto, que
acompanha a altura do "Comprar" em vez de ter altura fixa.

**Foco de teclado visível.** Contorno amarelo de 4px com deslocamento, e no modo de alto
contraste ele vira fundo amarelo com texto preto.

**Estrutura semântica.** `header`, `main`, `nav`, `section` com `aria-labelledby`, link
"pular para o conteúdo", `alt` em todas as imagens, `aria-live` para avisar mudanças de
estado.

**Movimento opcional.** `prefers-reduced-motion` desliga transições e rolagem suave.

## Como testar

**Sem instalar nada**

1. Navegue pelo site inteiro só com `Tab` e `Enter` — dá para chegar em tudo e sempre dá
   para ver onde você está?
2. Aumente a letra até 150% e reduza a janela para 360px de largura — algo quebra ou some?
3. Ligue o alto contraste e confira se todo texto continua legível.
4. Clique em "Ouvir a página" e escute até o fim.

**Com leitor de tela**

- Windows: [NVDA](https://www.nvaccess.org/) (grátis)
- macOS/iOS: VoiceOver (`Cmd + F5`)
- Android: TalkBack

Percorra a página inteira só de ouvido, sem olhar para a tela. É o teste mais honesto.

**Automatizado**

Rode o [axe DevTools](https://www.deque.com/axe/devtools/) ou o Lighthouse (aba
Accessibility) no navegador.

## Limitações conhecidas

- A leitura em voz alta usa a voz instalada no aparelho. A qualidade varia bastante entre
  Android, iOS e Windows, e alguns navegadores mais antigos não têm a API — nesse caso o
  botão simplesmente não aparece.
- As ilustrações dos produtos são genéricas e têm `alt` descritivo, mas nada substitui uma
  foto real com descrição escrita por quem conhece o produto.
- O site não foi testado com usuários reais com deficiência visual. Esse é o próximo passo
  mais valioso — meia hora com uma pessoa usando leitor de tela revela mais do que qualquer
  auditoria automática.
