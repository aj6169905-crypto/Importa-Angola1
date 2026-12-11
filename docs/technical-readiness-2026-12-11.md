# Importa Angola — estado técnico da versão 1.0.1
**Actualizado:** 11 de Dezembro de 2026

## Produção
- Worker de produção: https://importa-angola1.aj6169905.workers.dev
- Painel administrativo: https://importa-angola1.aj6169905.workers.dev/admin.html
- Publicação do release: GitHub Actions run 48838073640 — success.
- O frontend publicado inclui catálogo de fornecedores/produtos, favoritos, Academia, Premium, histórico e perfil.
- IMPORTA AI mantém 3 consultas gratuitas por dia.
- A página inicial, admin.html, manifesto PWA e Digital Asset Links responderam correctamente na verificação externa.

## Supabase
- Projecto correcto: `cebzzqhdhwftoremfyys`, estado ACTIVE_HEALTHY.
- Migrações consultáveis pelo conector e SQL executável.
- Dois perfis e duas atribuições administrativas; um fornecedor aprovado; quatro planos Premium.
- Ainda sem produtos de fornecedor publicados, compras/enrollments da Academia ou favoritos de utilizadores.
- Buckets `premium-proofs` e `academy-private` são privados.
- `user_favorites` existe, tem RLS activo, e políticas limitam leitura/remoção aos próprios registos e inserção a fornecedores/produtos/conteúdos aprovados.
- A função `save_my_profile` está presente e protegida para gravar o próprio perfil. A verificação estática não substitui um teste autenticado com conta real.
- Verificação de segurança do Supabase não devolveu achados críticos. Permanecem avisos de revisão/optimização de funções SECURITY DEFINER; não foi desactivado RLS nem alargado acesso público.

## Android 1.0.1
- App principal: `ao.importaangola.app`, versionCode 2.
- Administração: `ao.importaangola.admin`, versionCode 2.
- Builds APK e AAB assinados: app principal run 48838161528 — success; admin run 48838030667 — success.
- Android SDK/API 36; Bubblewrap CLI 1.28.1.
- Digital Asset Links publicado para ambos os package names.
- Fingerprint SHA-256 extraído dos APKs: `1D:70:5A:1E:9F:B1:0A:7F:EF:2D:8E:83:97:79:DF:ED:62:9C:D7:25:22:52:AB:A1:26:0D:E6:22:33:E7:91:68`, coincidente com o fingerprint servido em produção.
- O APK principal e o APK administrativo foram descarregados e extraídos para validação de assinatura. Não foram instalados num dispositivo Android físico nesta sessão.
- Artefactos do GitHub Actions expiram após 7 dias; cópias APK desta entrega foram guardadas fora do repositório para instalação.

## Testes ainda necessários com conta/dispositivo real
1. Instalar os APKs num Android físico e confirmar abertura TWA sem barra do navegador.
2. Login, logout, recuperação de palavra-passe e sessão expirada.
3. Gravação de perfil, histórico, favoritos e uploads.
4. Submissão e aprovação de um produto de fornecedor.
5. Pedido e aprovação de pagamento Premium.
6. Compra, aprovação de pagamento, acesso a conteúdo e certificado na Academia.
7. Teste real do IMPORTA AI e confirmação da quota.
8. Revisão de política de privacidade, eliminação efectiva de conta, Data safety e requisitos da Google Play para Angola.

## Limites
- A instalação directa por APK está preparada; a submissão à Google Play ainda não foi realizada.
- Não há conteúdo de produtos ou Academia suficiente na base de dados para validar ciclos comerciais completos.
- A taxa de câmbio permanece manual até haver fornecedor com licença comercial adequada.
- As traduções ainda não estão completas em todas as mensagens e formulários.
