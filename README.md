# EcoRota Curitiba — pacote para GitHub Pages

Site estático responsivo com quatro páginas: Início, Como funciona, Contato e Sistema. Cada HTML inclui seu próprio estilo e navegação para não perder a formatação quando a página é aberta isoladamente; os arquivos CSS e JavaScript compartilhados também acompanham o pacote como fonte de referência. Os links entre páginas são relativos e funcionam em GitHub Pages.

## Demonstração
Na página `sistema.html`, clique em **Explorar demonstração**. É possível cadastrar/editar/excluir pontos, associar materiais, dias e horários, gerar rotas e validar coletas. As alterações aparecem nas telas correspondentes e ficam apenas no armazenamento local deste navegador. **Não há autenticação real nem sincronização entre dispositivos; não use dados reais.**

## Publicar no GitHub Pages
1. Extraia todo o conteúdo do ZIP na raiz do repositório (onde ficará `index.html`).
2. Envie os arquivos ao GitHub na branch `main`.
3. No repositório, abra **Settings → Pages** e selecione **GitHub Actions** como fonte de publicação.
4. O fluxo incluído em `.github/workflows/pages.yml` fará a publicação. Acompanhe o resultado em **Actions**.

## Supabase e uso real
O GitHub Pages publica arquivos estáticos; não fornece autenticação nem banco de dados. O arquivo `supabase-schema.sql` é uma base inicial de tabelas e políticas RLS, mas o frontend deste pacote **ainda não está conectado ao Supabase**. Antes de usar informações reais, é necessário implementar e testar a integração de login e operações de leitura/gravação; nunca inclua uma chave `service_role` ou qualquer segredo no site público.

## Conteúdo
- `index.html`, `como-funciona.html`, `contato.html`, `sistema.html`: páginas completas e navegáveis.
- `styles.css`, `nav.js`, `app.js`: fontes compartilhadas de estilo e comportamento da demonstração.
- `supabase-schema.sql`: esquema inicial para planejamento da integração futura.
- `.github/workflows/pages.yml`: publicação automática no GitHub Pages.
- `.nojekyll`: evita processamento desnecessário do site pelo Jekyll.
