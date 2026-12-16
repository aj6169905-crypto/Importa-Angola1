# Arquitectura do Ecossistema Importa Angola

## 1. Princípio de arquitectura

O Importa Angola é um ecossistema composto por três aplicações independentes, ligadas a uma infraestrutura partilhada:

1. **Aplicação principal** — clientes e utilizadores.
2. **Aplicação de Administração** — proprietário, administradores e equipa autorizada.
3. **Aplicação de Fornecedores** — fornecedores convidados e aprovados, para gestão das suas lojas e produtos.

As aplicações têm interfaces, publicação e ciclos de actualização próprios. Partilham autenticação e dados no Supabase, respeitando o isolamento por função e por registo. A Central de Automação coordena eventos e tarefas dos três canais.

## 2. Endereços de desenvolvimento

- Aplicação principal: https://importa-angola1-preview.aj6169905.workers.dev/
- Administração: https://importa-angola-admin-preview.aj6169905.workers.dev/
- Fornecedores: https://importa-angola-fornecedores-preview.aj6169905.workers.dev/
- Marketplace (gestão e catálogo): https://importa-angola1-preview.aj6169905.workers.dev/marketplace.html

Os Workers de administração e fornecedores são aplicações DEV independentes. Os caminhos antigos /admin.html e /fornecedores.html no Worker principal redireccionam para as respectivas aplicações independentes.

## 3. Infraestrutura e isolamento

- Supabase DEV: `stdlhlgdmoxzrzliownz`.
- Supabase produção: `cebzzqdhwhftoremfyys` — não modificar durante desenvolvimento e testes.
- Cloudflare Workers separados para principal, administração e fornecedores.
- Supabase Auth para identidade.
- Postgres/RLS para autorização ao nível da base de dados.
- Storage para imagens de produtos.
- Edge Functions para operações de servidor.
- Central de Automação para eventos, tarefas, execuções, erros e auditoria.

Nunca colocar service_role keys no frontend. A chave publishable pode estar no cliente; a segurança efectiva deve ser aplicada por RLS e funções de servidor.

## 4. Funções e permissões

- **buyer**: consulta catálogo público aprovado; gere favoritos; cria e acompanha apenas os seus pedidos.
- **supplier**: gere o próprio perfil e produtos; não vê contactos privados de compradores nem gere pedidos de clientes.
- **staff**: acesso limitado aos módulos e operações que lhe forem atribuídos.
- **admin**: gestão de fornecedores, produtos, pedidos, cotações, comissões, equipa, pagamentos e automações.

A ocultação de botões não é controlo de segurança. Toda a operação sensível deve ser validada no servidor e pelas políticas RLS. A administração deve usar funções de servidor para operações privilegiadas.

## 5. Aplicação principal

A aplicação pública concentra IMPORTA AI, calculadoras, catálogo/Marketplace, Premium, Academia, histórico e perfil. A quota gratuita do IMPORTA AI mantém-se em 3 consultas por dia.

No Marketplace, o comprador pode pesquisar, filtrar por categorias, consultar produtos e guardar favoritos. O botão Comprar cria um pedido para a equipa Importa Angola; não encaminha o comprador directamente ao fornecedor.

## 6. Modelo comercial do Marketplace

1. Comprador escolhe produto, quantidade e destino.
2. O pedido é registado e associado ao comprador.
3. A equipa Importa Angola analisa preço, frete, taxas, despesas e margem.
4. A equipa prepara uma cotação.
5. O comprador aceita ou rejeita.
6. Após aceitação e confirmação dos pagamentos aplicáveis, a equipa acompanha aquisição, transporte e entrega.
7. O resultado e a comissão/margem específica da operação ficam registados.

A comissão é configurável por pedido; não existe uma taxa universal obrigatória. Os pagamentos começam por confirmação manual (por exemplo, transferência ou Multicaixa Express), sem presumir integração automática.

## 7. Aplicação de fornecedores

A aplicação de fornecedores é um PWA separado. O acesso é condicionado a convite associado ao email exacto, autenticação e perfil de fornecedor. O perfil fica pendente até aprovação administrativa.

Depois de aprovado, o fornecedor pode gerir a própria loja e submeter produtos, imagens, preço indicativo, moeda, quantidade mínima, origem, disponibilidade e descrição. Os produtos ficam pendentes de moderação. Alterações relevantes podem exigir nova revisão.

O fornecedor não pode:
- ver email ou telefone privado de compradores;
- contactar compradores por meio do Marketplace;
- receber ou gerir directamente pedidos dos compradores;
- aprovar a própria loja ou os próprios produtos;
- contornar a equipa Importa Angola.

A publicação pública exige produto aprovado e fornecedor aprovado. A equipa Importa Angola controla a relação comercial com o comprador.

## 8. Administração

A aplicação administrativa é separada e restrita. Deve consolidar:
- indicadores operacionais e comerciais;
- clientes e histórico de pedidos;
- convites, verificação e suspensão de fornecedores;
- moderação de produtos;
- pedidos, cotações, estados e acompanhamento;
- comissões e resultados por operação;
- Premium, pagamentos e Academia;
- equipa, papéis e permissões;
- Central de Automação, auditoria e alertas.

Os colaboradores recebem acesso mínimo necessário, sem acesso total por defeito.

## 9. Central de Automação

A Central recebe eventos das aplicações e cria tarefas/execuções rastreáveis. Eventos previstos:
- novo fornecedor → tarefa de verificação;
- novo produto → tarefa de moderação;
- novo pedido → tarefa de análise;
- alteração de estado → histórico/notificação interna;
- pedido aceite → tarefa de acompanhamento;
- importação concluída → apuramento do resultado/comissão.

O painel deve mostrar fila, tarefas pendentes, execuções, falhas, tentativas, histórico e métricas. Deve suportar idempotência, retries controlados, registo de auditoria e alertas de falha. Não deve executar pagamentos nem enviar mensagens externas sem autorização explícita. Aprovações comerciais e financeiras permanecem humanas.

## 10. Segurança e operação

- RLS para compradores, fornecedores e administração.
- Fornecedor só acede a registos associados ao seu `owner_user_id`.
- Comprador só consulta os seus pedidos e favoritos.
- Catálogo público expõe apenas campos aprovados e não inclui contactos privados.
- Convites são associados a email, têm validade e são consumidos após criação do perfil.
- Campos de aprovação e verificação são protegidos contra auto-aprovação.
- Uploads de imagens são limitados a tipos e tamanhos permitidos e a pastas do fornecedor.
- Operações administrativas privilegiadas devem ser executadas por função segura de servidor.
- Eventos e execuções devem conservar histórico para auditoria.

## 11. Estado de implementação (16-12-2026)

### Publicado em DEV
- Aplicação principal e Marketplace no Worker de preview.
- Administração num Worker separado.
- Fornecedores num Worker separado e instalável como PWA.
- Redireccionamentos dos caminhos antigos para as aplicações independentes.
- Portal de fornecedores com autenticação, convite, perfil, catálogo próprio, imagens, estado de moderação e submissão/edição.
- Ligação da administração ao portal de fornecedores.
- Migrações e políticas de DEV para convites, favoritos, moderação e pedidos.
- Processador de eventos Marketplace na Edge Function de DEV.

### Validado até agora
- Endpoints públicos dos três Workers respondem.
- Os health endpoints identificam o ambiente DEV e o projecto Supabase DEV.
- O redireccionamento legado para administração e fornecedores funciona.
- A página de administração e o portal de fornecedores são entregues pelos Workers independentes.
- A tabela e políticas RLS de fornecedores/produtos/convites e Storage foram consultadas.
- A aplicação não foi ligada ao projecto Supabase de produção.

### Ainda pendente antes de produção
- Testes ponta a ponta com contas distintas de comprador, fornecedor, administrador e colaborador.
- Teste real de convite, confirmação de email, aprovação, upload, moderação, favoritos, pedido, cotação e fecho de importação.
- Confirmar e testar o schema de todos os módulos de administração e automação.
- Validar o processador de filas com eventos reais e casos de falha/retry.
- Configurar e validar agendamento contínuo da Central.
- Revisão final de segurança, políticas Storage, gestão de sessões e protecção contra palavras-passe comprometidas.
- Testes em Android e instalação PWA.
- Aprovação explícita antes de qualquer promoção/merge para produção.

## 12. Regra de lançamento

Desenvolvimento e testes ficam no projecto Supabase DEV e nos Workers de preview. Não fazer merge, migração, alteração de chaves, nem deploy para produção sem revisão e autorização explícita do proprietário.
