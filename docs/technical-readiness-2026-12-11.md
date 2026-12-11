# Importa Angola — preparação técnica para testes
**Data:** 11 de Dezembro de 2026  
**Ambiente alterado:** apenas a branch `preview/cloudflare-importa-angola` e o Worker de preview.  
**Produção:** preservada; nenhum deploy foi feito para `importa-angola1`.

## Alterações desta sessão
1. Adicionado `supabase/diagnostics/20261211_readiness_audit.sql`: quatro consultas somente de leitura para inventariar tabelas obrigatórias, RLS/policies/grants, funções críticas e buckets de Storage. Não altera dados nem estrutura.
2. Actualizada a versão da cache PWA de `importa-angola-shell-v6` para `v7`, para forçar a renovação dos recursos estáticos nos dispositivos que já instalaram a aplicação.
3. Corrigidas mensagens de erro da área de Favoritos: a interface já não presume que a migração está ausente quando qualquer consulta falha; agora orienta a verificar tabela, RLS, permissões e ligação.

## Verificações realizadas
- O projecto Supabase `cebzzqdhwhftoremfyys` aparece como `ACTIVE_HEALTHY` na listagem de projectos.
- O conector Supabase permite listar projectos, mas as operações de metadados e SQL desta sessão falharam com `MCP error -32600: You do not have permission to perform this action`. Isto é uma falha do conector nesta sessão; não prova falta de autorização no projecto nem que o projecto esteja inactivo.
- Verificação sintáctica dos scripts inline passou em `public/index.html`, `public/admin.html` e `public/supplier-review.html`.
- A workflow de preview publicou os commits anteriores com sucesso. A última publicação do Worker de preview observada antes deste relatório foi em 11-12-2026 00:07:58 UTC. O commit mais recente desta sessão ainda deve ser confirmado na workflow antes dos testes.
- O Worker de produção manteve a versão anterior, sem alterações.

## Inventário esperado a confirmar no Supabase
O código cliente/admin referencia, entre outras, estas tabelas: `profiles`, `calculation_history`, `suppliers`, `supplier_products`, `user_favorites`, `premium_plans`, `premium_payment_settings`, `premium_payment_requests`, `premium_subscriptions`, `importa_ja_students`, `academy_categories`, `academy_products`, `academy_cohorts`, `academy_orders`, `academy_payment_requests`, `academy_enrollments`, `academy_course_modules`, `academy_course_lessons`, `academy_lesson_progress`, `academy_attendance`, `academy_certificates`, `ai_daily_usage`, `ai_quota_reservations` e `ai_request_rate_limits`.

O repositório contém actualmente apenas uma migration SQL versionada em `supabase/migrations` (marketplace/favoritos). Isso não prova que as restantes tabelas não existam: algumas alterações podem ter sido aplicadas directamente no projecto. Porém, é uma lacuna de rastreabilidade que deve ser reconciliada antes de futuras alterações de esquema.

## Bloqueios funcionais já conhecidos
- O marketplace tem um fornecedor aprovado, mas ainda não tem produtos publicados; o fluxo produto-submissão-aprovação-publicação precisa de um registo real para E2E.
- A Academia ainda não tem produtos publicados, compras ou inscrições para validar o ciclo completo.
- A conversão automática de moeda continua intencionalmente desactivada até existir uma fonte com licença comercial adequada. O conversor manual continua disponível.
- As traduções estão parciais: os elementos com `data-i18n` são traduzidos, mas muitos formulários, avisos e mensagens dinâmicas ainda não têm tradução integral.
- A auditoria de segurança das políticas RLS e das funções `SECURITY DEFINER` continua pendente da leitura efectiva do esquema.

## Plano de validação para a próxima sessão
1. Executar separadamente as quatro consultas do ficheiro `supabase/diagnostics/20261211_readiness_audit.sql` no SQL Editor do projecto correcto.
2. Comparar tabelas, colunas, constraints, RLS, policies, grants, funções e buckets com o código.
3. Corrigir apenas diferenças confirmadas, com migrations aditivas e sem apagar dados.
4. Testar autenticação, perfil, calculadora/histórico, fornecedores, favoritos, pagamentos Premium, Academia, biblioteca e certificados.
5. Testar submissão e aprovação real de pelo menos um produto de fornecedor e um produto da Academia.
6. Confirmar o último deploy do preview e testar em Android; só depois avaliar publicação em produção.

**Critério de lançamento:** não publicar em produção enquanto houver erros de segurança, falhas de gravação, tabelas/funções em falta ou fluxos críticos sem teste.
