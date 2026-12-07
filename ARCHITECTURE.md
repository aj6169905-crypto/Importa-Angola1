# Arquitectura de marca e domínio — IMPORTA ANGOLA

Estado: preparação em branch; ainda não publicada em produção.

## Decisões do proprietário

- Marca actualmente apresentada: IMPORTA ANGOLA.
- Domínio futuro preferido: `ImportaAngola.com`.
- Origem principal futura: `https://importaangola.com` (sem `www`).
- A mudança de domínio e qualquer mudança de marca devem acontecer no momento certo, antes da publicação na Google Play.
- O nome comercial pode mudar no futuro sem alterar a identidade técnica nem reconstruir a plataforma.

## Fonte de configuração

O Worker está configurado para servir os ficheiros de `./public` (ver `wrangler.jsonc`). Por isso, os ficheiros de produção são os que estão em `public/`. Existem ficheiros HTML e manifestos antigos na raiz do repositório; não os tratar como fonte de produção sem primeiro alterar e verificar a configuração do Worker.

`public/app-config.js` centraliza apenas dados públicos:
- nome, nome curto, tagline e descrição da marca;
- origem de produção actual;
- domínio futuro preferido, ainda não activado;
- Android Application ID;
- URL e publishable key do Supabase.

A publishable key do Supabase é destinada ao cliente. Nunca colocar neste ficheiro service-role keys, passwords, tokens privados, chaves Gemini ou credenciais do keystore.

## Dependências que devem permanecer estáveis

- Android Application ID: `ao.importaangola.app`.
- Chave de assinatura Android já criada pelo proprietário.
- Dados, utilizadores e autenticação no Supabase.
- Serviços e rotas de backend no Cloudflare.
- Estrutura de dados e identificadores internos.

Uma mudança de nome comercial não é motivo para alterar estes elementos.

## Quando mudar a marca

Actualizar em conjunto:
1. `public/app-config.js` — nome, nome curto, tagline e descrição.
2. `public/manifest.webmanifest` — `name`, `short_name` e descrição (manifesto PWA é JSON estático).
3. Logótipo e ícones oficiais, após confirmação dos ficheiros finais.
4. Nome de apresentação Android no manifesto TWA, quando o projecto TWA estiver inicializado.
5. Ficha da Google Play e materiais de apresentação, antes da publicação.

Não alterar o Android Application ID nem gerar uma nova chave apenas por causa de uma mudança de marca.

## Quando migrar o domínio

1. Confirmar compra e controlo do domínio.
2. Ligar o domínio ao Cloudflare Worker sem remover imediatamente a origem antiga.
3. Actualizar a origem activa em `public/app-config.js` e validar os redireccionamentos.
4. Configurar URLs de redireccionamento permitidos no Supabase Auth e testar login, confirmação e recuperação de palavra-passe.
5. Rever CORS, CSP e integrações externas com base nos endpoints realmente utilizados.
6. Publicar Digital Asset Links no novo domínio com o package name e fingerprint de assinatura reais.
7. Actualizar as origens confiáveis da TWA e testar em Android real.
8. Manter a origem antiga durante a transição e só a desactivar depois da validação.

A origem futura registada no ficheiro de configuração é apenas uma preferência documental. Não configura DNS, não altera o Worker e não activa redireccionamentos.

## Estado desta preparação

- [x] Branch isolada criada para a alteração.
- [x] Configuração pública central criada.
- [x] PWA e painel administrativo preparados para ler a mesma configuração de marca e Supabase.
- [x] Service Worker actualizado para guardar o novo ficheiro de configuração e renovar a cache.
- [x] Script de validação automatizada criado em `scripts/validate-pwa-config.mjs`.
- [ ] Executar a validação automática depois da integração, porque este workflow novo ainda não existe na branch principal.
- [ ] Teste funcional do preview; o Netlify Deploy Preview está protegido por Team Access e não expôs a aplicação para teste anónimo.
- [ ] Aprovação e integração na branch principal.
- [ ] Deploy de produção e testes pós-deploy.

## Ficheiros de produção tocados nesta preparação

- `public/app-config.js` (novo)
- `public/index.html`
- `public/admin.html`
- `public/sw.js`

O manifesto PWA mantém o nome actual nesta fase. Deve ser actualizado apenas quando uma mudança real de marca for aprovada.
