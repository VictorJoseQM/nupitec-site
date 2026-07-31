/* =====================================================================
   NUPITEC — configuração do site
   =====================================================================

   Preencha os dois campos abaixo com os dados do projeto no Supabase:
     Supabase → Project Settings → API
       • "Project URL"        →  supabaseUrl
       • "anon" / "public"    →  supabaseAnonKey

   Enquanto estiverem vazios, o site mostra o aviso de manutenção e o
   painel avisa que ainda não foi configurado. Não existe nenhuma cópia
   dos produtos nem senha guardada dentro do site — de propósito.

   ---------------------------------------------------------------------
   PODE ESTA CHAVE FICAR AQUI, À VISTA DE TODOS?  Sim.
   A chave "anon" é pública por natureza — ela só diz "sou um visitante".
   Quem protege os dados são as políticas de Row Level Security que o
   arquivo supabase/instalacao.sql cria: visitante lê, só quem fez login
   escreve.

   NUNCA coloque aqui a chave "service_role" (nem em qualquer arquivo
   do site). Essa ignora todas as políticas de segurança.
   ===================================================================== */

window.NUPITEC_CONFIG = {
  supabaseUrl: 'https://mgcbxutultdswigjyxjy.supabase.co',
  supabaseAnonKey: 'sb_publishable_kWBkD94Os8E2I94FF1VjMA_-VR1roBx',

  // Registrar visitas e cliques em "Comprar" no banco (métricas reais).
  // Deixe false se preferir não coletar nada.
  metricas: true,

  // WhatsApp usado nos botões de compra (só dígitos, com DDI e DDD).
  whatsapp: '5598987154590',

  // Como o site se comporta quando o banco não responde:
  //   'secao'  → só a área de produtos vira aviso de manutenção;
  //              "Sobre" e "Contato" continuam visíveis (recomendado,
  //              o visitante ainda acha o telefone e o Instagram).
  //   'pagina' → o site inteiro vira a página de manutenção.
  manutencao: 'secao'
};
