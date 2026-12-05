# Plano de lançamento Android — IMPORTA ANGOLA

Estado: preparação técnica em curso. Este documento não representa aprovação para publicação.

## 1. Estratégia técnica

- Aplicação principal: PWA alojada no Cloudflare Workers.
- Origem actual: https://importa-angola1.aj6169905.workers.dev
- Base de dados e autenticação: Supabase.
- Aplicação Android: Trusted Web Activity (TWA), gerada com Bubblewrap, para abrir a PWA em ecrã inteiro.
- Formato de submissão Google Play: Android App Bundle (AAB).
- Target SDK mínimo para novas submissões em 31-08-2026: Android 16 / API 36.

A aplicação web continua a ser a fonte única da experiência e dos dados. A versão Android será um invólucro TWA e não uma segunda aplicação com base de dados própria.

## 2. Preparação PWA concluída nesta fase

- Manifesto com nome, idioma pt-AO, orientação vertical, cores e ícones.
- Ícones SVG da aplicação em tamanhos declarados 192x192 e 512x512.
- Aviso de instalação com o evento beforeinstallprompt, quando o navegador suportar.
- Service Worker com cache limitada ao shell estático.
- Pedidos a outras origens e dados dinâmicos de conta não são colocados na cache offline.

Limitação: offline significa apenas que a estrutura básica pode abrir. Login, IMPORTA AI, pagamentos, fornecedores e dados sincronizados exigem ligação à internet.

## 3. Dados Android que ainda precisam de decisão

Não fixar estes valores antes de confirmação do proprietário:

- Application ID / package name: PENDENTE.
- Nome público do programador na Play Store: PENDENTE.
- Tipo de conta Play Console: pessoal ou organização, conforme situação legal real.
- Chave de assinatura Android: PENDENTE; deve ser criada e guardada em local seguro com cópia de segurança.
- Impressão digital SHA-256 do certificado de assinatura: PENDENTE.
- Digital Asset Links em /.well-known/assetlinks.json: PENDENTE até existirem package name e certificado finais.

O package name e a chave de assinatura são decisões de longo prazo. Não usar identificadores provisórios num lançamento público.

## 4. Condições para criar e validar o AAB

1. Confirmar package name e nome do programador.
2. Gerar o projecto TWA com Bubblewrap a partir do manifesto.
3. Configurar target SDK 36 ou superior.
4. Gerar e proteger a chave de assinatura.
5. Publicar Digital Asset Links com o package name e fingerprint SHA-256 exactos.
6. Construir o AAB assinado.
7. Instalar e testar em Android real, incluindo login, navegação, links externos, upload de comprovativos, voltar/fechar e comportamento sem rede.
8. Confirmar que a TWA permanece verificada; sem Digital Asset Links válidos, o Android pode abrir uma Custom Tab com interface do navegador.

## 5. Requisitos Google Play antes da produção

- Conta Play Console verificada e taxa de registo aplicável paga.
- Ficha da loja: nome, descrição, ícone, screenshots, categoria, contacto e classificação etária.
- Política de privacidade pública, acessível sem login, ligada na ficha e dentro da aplicação.
- Formulário Data safety coerente com a recolha real de dados e SDKs.
- Declaração sobre anúncios, público-alvo e classificação de conteúdo.
- Acesso de revisão para funcionalidades protegidas por autenticação.
- Processo claro de eliminação de conta e dos dados associados.
- Testes internos e, quando aplicável, teste fechado exigido à conta.

A política de privacidade e Data safety devem reflectir exactamente o comportamento real da aplicação; não preencher declarações por suposição.

## 6. Bloqueios funcionais identificados antes de produção

- Ainda não foi encontrado no frontend um mecanismo de eliminação de conta. É necessário desenhar e implementar um processo seguro que elimine os dados associados, respeitando obrigações legais de retenção.
- Configurar os dados de recebimento e validar o fluxo real de pagamentos antes de vender planos.
- Publicar fornecedores reais e conteúdos reais da Academia, sem dados de demonstração.
- Testar registo, confirmação de e-mail, recuperação de palavra-passe, sessão expirada e encerramento de sessão.
- Fazer testes de ponta a ponta de IMPORTA AI com utilizador normal e Premium.
- Confirmar o acesso administrativo e os procedimentos de suporte.

## 7. Sequência recomendada

A. PWA instalável e teste em Android real.
B. Fecho dos bloqueios de privacidade, conta, pagamentos e conteúdo.
C. Geração do TWA/AAB e validação Digital Asset Links.
D. Teste interno e teste fechado conforme o tipo/idade da conta Play Console.
E. Publicação gradual e monitorização de erros, pagamentos e suporte.

## 8. Segurança operacional

- Nunca colocar chaves Supabase service-role, chaves de IA ou chaves privadas de assinatura no frontend ou no repositório.
- A chave Android de assinatura deve ter cópia de segurança offline e acesso restrito.
- Não publicar AAB assinado nem ficheiros keystore em repositórios públicos.
- Não activar pagamentos reais sem confirmar beneficiário, instruções, comprovativos e processo de reconciliação.

## 9. Nota específica sobre Angola e pagamentos Google Play

A tabela oficial de localizações indica que Angola suporta registo de programadores, mas não registo de comerciantes. Por isso, é possível preparar uma conta de programador, mas não se deve assumir que o perfil angolano pode receber pagamentos de aplicações ou configurar todos os produtos Google Play Billing.

Antes de activar compras digitais na versão distribuída pela Play Store, confirmar a disponibilidade efectiva do Google Play Billing para os países de distribuição e a política aplicável. Premium, funcionalidades digitais e cursos acessíveis dentro da aplicação são categorias que normalmente entram na política de pagamentos digitais. Não contornar a política através de links ou botões externos sem confirmar uma excepção aplicável.

Estratégia provisória: não activar compras digitais na versão Play até esta análise estar concluída. Manter a versão web independente e não confundir a distribuição gratuita da aplicação com a capacidade de cobrar dentro da Play Store.
