# Arquitectura do ecossistema Importa Angola

## Objectivo

Organizar o Importa Angola como três aplicações independentes ligadas à mesma infraestrutura, com a Central de Automação como coordenadora dos processos. O projecto é desenvolvido e testado exclusivamente no Supabase DEV `stdlhlgdmoxzrzliownz`. O projecto de produção `cebzzqdhwhftoremfyys` e o Worker de produção `importa-angola1` não devem ser alterados durante esta fase.

## Aplicações

1. **Aplicação principal** (`public/index.html`): clientes, IMPORTA AI (quota gratuita de 3 consultas/dia), calculadoras, fornecedores/catálogo, Marketplace, favoritos, pedidos, Premium, Academia, histórico e perfil.
2. **Administração** (`public/admin.html`): gestão interna de utilizadores, fornecedores, Marketplace, produtos, pedidos, cotações, comissões, Premium, Academia, equipa, indicadores e Central de Automação. A área Marketplace/Automação existente deve ser integrada na navegação administrativa, sem conceder acesso a não administradores.
3. **Portal de Fornecedores** (`fornecedores.html`): aplicação independente para autenticação por convite, perfil empresarial, gestão da loja, produtos, imagens, preços indicativos, quantidade mínima, disponibilidade e estado de moderação.

As interfaces podem ser publicadas em rotas/subdomínios distintos, mas usam o mesmo projecto Supabase e os mesmos registos de negócio. A separação de interface não substitui a autorização no servidor.

## Modelo de negócio Marketplace

- O fornecedor submete perfil e produtos; a administração valida ambos antes de publicação.
- O cliente pesquisa o catálogo aprovado, guarda favoritos e solicita uma importação.
- O botão Comprar cria um pedido dirigido exclusivamente à equipa Importa Angola.
- O comprador não recebe telefone, email privado ou contacto directo do fornecedor.
- A equipa analisa preço, quantidade, frete, taxas, despesas e margem/serviço; emite cotação e acompanha a operação.
- Pagamentos inicialmente manuais (transferência/Multicaixa Express); sem cobrança automática nesta fase.
- A comissão/margem é configurável por pedido, não uma percentagem universal.
- Não prometer prevenção total de fraude; comunicar que o modelo reduz exposição e centraliza a relação comercial.

## Perfis e fronteiras de segurança

- **buyer**: catálogo público aprovado, favoritos próprios, pedidos próprios e actualizações visíveis ao comprador.
- **supplier**: apenas o próprio perfil e produtos da própria loja; não pode ver compradores, pedidos, cotações, comissões, dados de outros fornecedores nem aprovar conteúdo próprio.
- **admin**: gestão integral, validada por `app_metadata.role=admin` e políticas RLS.
- **staff**: acesso limitado por função e módulo, a introduzir com permissões explícitas (não reutilizar a autorização total de admin).

RLS deve proteger todas as tabelas expostas. Views públicas devem usar `security_invoker=true` e expor apenas campos públicos. Nunca colocar service-role/secret keys nos clientes. As funções privilegiadas devem validar identidade e papel no servidor. Storage de imagens deve restringir uploads à pasta do fornecedor autenticado. Dados privados de fornecedores nunca devem aparecer na view pública.

## Central de Automação

Recebe eventos idempotentes das aplicações, cria tarefas e casos de revisão, regista execuções/logs, aplica tentativas limitadas e apresenta falhas. Processos manuais continuam a exigir intervenção: aprovação de fornecedores/produtos, emissão e aceitação de cotações, pagamentos e mensagens externas. A Central não deve executar pagamentos nem enviar mensagens externas sem autorização específica.

Eventos prioritários:
- supplier.created -> supplier_review
- product.submitted -> product_review
- import_request.created -> import_request_review
- quote.updated / quote.accepted -> acompanhamento interno
- import.status_changed -> histórico e notificação interna
- import.completed -> apuramento de custos/margem/comissão
- system.health_check / system.queue_metrics -> observabilidade

## Componentes técnicos

- Supabase Auth: identidade e sessão partilhadas.
- Postgres + RLS: fonte de verdade e fronteiras de acesso.
- Supabase Storage: imagens/documentos com políticas de pasta.
- Edge Functions: operações privilegiadas e processador de fila.
- Central de Automação: inbox, workflows, cases, tasks, executions e logs.
- Cloudflare Workers: entrega das aplicações e rotas.
- GitHub: código, migrations, revisão por PR e histórico.

## Endereços planeados

- Aplicação principal: `app.importaangola.com`
- Administração: `admin.importaangola.com`
- Fornecedores: `fornecedores.importaangola.com`

Estes subdomínios são propostas e só ficam activos depois de configuração DNS/Cloudflare e testes. Os URLs de preview DEV são distintos.

## Critérios de aceitação antes de produção

1. Login/logout e recuperação de sessão em cada aplicação.
2. Conta buyer não acede a páginas nem dados de fornecedor/admin.
3. Fornecedor sem convite não cria perfil; convite é vinculado ao email e expira/consome uma única vez.
4. Fornecedor só lê/edita o próprio perfil e produtos; não consegue aprovar produto nem editar campos de moderação.
5. Upload de imagens limitado a formatos/tamanho e pasta do fornecedor.
6. Catálogo público mostra apenas produto aprovado de fornecedor aprovado e não revela contactos privados.
7. Pedido do cliente fica ligado ao comprador e entra na fila de revisão administrativa.
8. Cotações, estados e comissões são controlados pela equipa; o fornecedor não vê pedidos.
9. Central processa eventos idempotentemente, trata falhas/retries e mantém auditoria.
10. Testes E2E com contas distintas buyer, supplier, admin e staff.
11. Testes de segurança/RLS, advisors e validação de desempenho.
12. Nenhuma alteração no projecto ou Worker de produção até aprovação explícita e revisão final.

## Estado / sequência de execução

- Fundação do Marketplace e da Central já existe no branch de desenvolvimento; parte das políticas RLS, convites, moderação, favoritos e roteamento de pedidos já foi aplicada ao DEV.
- O portal autónomo de fornecedores está a ser separado em `fornecedores.html`, reutilizando o modelo de dados e as políticas já existentes.
- Próximos trabalhos: ligar o portal ao Worker de preview; integrar a navegação administrativa; consolidar a aplicação principal; auditar workflows/cron e filas; executar E2E com contas separadas; concluir segurança e acessibilidade; só depois preparar release.
- Não considerar contagens históricas de execuções como prova de funcionamento correcto. Fazer ensaios novos, identificáveis e reversíveis.
