# Plano de lançamento Android — IMPORTA ANGOLA

Estado: preparação técnica em curso. Ainda não existe AAB assinado nem submissão à Google Play.

## 1. Decisões confirmadas

- Nome público da aplicação: IMPORTA ANGOLA.
- Tipo de conta Play Console: pessoal (escolhido pelo proprietário em 05-12-2026).
- Nome público do programador na Google Play: Zungueiro D'Benguela (confirmado pelo proprietário em 05-12-2026).
- Application ID / package name Android: `ao.importaangola.app` (confirmado pelo proprietário em 05-12-2026).
- Origem da aplicação: https://importa-angola1.aj6169905.workers.dev
- Repositório: aj6169905-crypto/Importa-Angola1, branch main.
- Identidade visual: arte original quadrada do IMPORTA ANGOLA recebida em 05-12-2026; PNGs 192 × 192 e 512 × 512 preparados localmente. Os ficheiros binários ainda não foram adicionados ao repositório.
- Contacto de suporte actualmente apresentado na aplicação: aj6169905@gmail.com.

## 2. Arquitectura

- Aplicação principal: PWA alojada no Cloudflare Workers.
- Base de dados e autenticação: Supabase.
- Aplicação Android: Trusted Web Activity (TWA), preparada com Bubblewrap.
- Formato de submissão Google Play: Android App Bundle (AAB).
- Target SDK para novas submissões em Dezembro de 2026: Android 16 / API 36 ou superior.

A aplicação web continua a ser a fonte única da experiência e dos dados. A versão Android será uma TWA, não uma segunda aplicação com base de dados própria.

## 3. PWA e publicação actual

- Manifesto PWA disponível em /manifest.webmanifest.
- Service Worker activo com cache limitada ao shell estático.
- Aviso de instalação PWA integrado no frontend.
- Página pública de pedido de eliminação publicada em /delete-account.
- Cloudflare Workers Build do commit 86ea33ca891061a89b6a261e639230069cad969a terminou com outcome success em 05-12-2026.
- URL de produção: https://importa-angola1.aj6169905.workers.dev

Limitação: offline significa apenas que a estrutura básica pode abrir. Login, IMPORTA AI, pagamentos, fornecedores e dados sincronizados exigem internet.

## 4. Ícone da aplicação

O proprietário indicou ter enviado a arte original do logótipo, mas os PNGs correspondentes não estão disponíveis no repositório nem no ambiente de trabalho desta sessão; a conversão anteriormente mencionada não pôde ser verificada. O manifesto de produção continua a apontar para os SVG provisórios. Não alterar o manifesto para apontar para imagens que ainda não estão publicadas. A arte não deve ser declarada `maskable` sem criar e validar uma versão com zona segura.

## 5. Conta pessoal Play Console — preparação

O proprietário escolheu uma conta pessoal. Para a criação/verificação, preparar directamente no Play Console:
- Conta Google activa e acesso ao e-mail/telefone de contacto.
- Nome público do programador (pode ser diferente do nome legal).
- Nome legal e morada exactamente como constam no perfil Google Payments.
- Documento de identificação angolano válido, emitido pelo Estado.
- Comprovativo de morada em nome do titular, com morada completa correspondente exactamente ao perfil e emissão nos últimos 90 dias (por exemplo, factura de serviço ou extracto bancário/cartão, conforme aceitação indicada pela Google).
- Verificação de e-mail, telefone e identidade.
- Verificação de acesso a um dispositivo Android através da aplicação móvel Play Console, quando solicitada.
- Taxa de registo única indicada pela Google: US$25; não pagar nem iniciar registo sem autorização expressa do proprietário.

Atenção à privacidade: a Google informa que, em contas pessoais, o nome legal, país e e-mail do programador são mostrados na Google Play. Se houver monetização através da Play, a morada completa também pode ser mostrada. O titular deve considerar isto antes de concluir o perfil. Não inserir documentos de identificação ou comprovativos neste repositório nem enviá-los no chat; introduzi-los apenas no fluxo oficial seguro da Google.

A conta pessoal nova fica sujeita a teste fechado com pelo menos 12 testadores inscritos continuamente durante 14 dias antes de pedir acesso à produção. O proprietário deve organizar testadores reais e recolher feedback; não comprar inscrições nem simular actividade.

## 6. Verificação técnica da publicação web — 05-12-2026

Verificação externa da produção Cloudflare:
- A raiz da aplicação responde e apresenta o ecrã de autenticação.
- /manifest.webmanifest está acessível e declara IMPORTA ANGOLA, pt-AO, modo standalone e orientação portrait.
- O manifesto publicado referencia apenas os ícones SVG provisórios (192 e 512). A arte original foi indicada como enviada, mas os PNGs correspondentes não estão disponíveis no repositório nem no ambiente desta sessão; falta obter os ficheiros verificáveis, adicioná-los e actualizar/publicar o manifesto.
- /.well-known/assetlinks.json ainda não está configurado: o pedido está a receber a página HTML da aplicação (fallback SPA), não um JSON Digital Asset Links. Não criar um ficheiro fictício nem publicar fingerprints inventados.
- O manifesto na raiz do repositório difere do manifesto em public/; o Worker serve os recursos de public/. Manter esta distinção em futuras alterações para não editar o ficheiro errado.

Conclusão: PWA publicada, mas a associação Android ainda não está verificada. Não existe AAB assinado nem pacote pronto para Play Store.

## 7. TWA / assinatura — preparação documentada; build ainda por fazer

Guia técnico criado em `ANDROID_TWA_SETUP.md`, com valores confirmados, sequência Bubblewrap, requisitos de assinatura, Digital Asset Links e critérios de aceitação.

Workflow remoto criado em `.github/workflows/android-twa-build.yml`:
- Disparo exclusivamente manual pelo GitHub Actions.
- Não publica na Play Store nem faz deploy da PWA.
- Exige `android/twa-manifest.json` e quatro segredos Actions: `ANDROID_KEYSTORE_BASE64`, `ANDROID_KEYSTORE_PASSWORD`, `ANDROID_KEY_ALIAS` e `ANDROID_KEY_PASSWORD`.
- O keystore é restaurado apenas no runner temporário e removido no fim do trabalho.
- O AAB, quando produzido, é guardado como artefacto temporário por 7 dias.
- O workflow ainda não foi executado: o projecto TWA e a chave de assinatura ainda não existem. A arte oficial foi recebida e convertida, mas os PNGs ainda não estão publicados no repositório.

Próximas acções técnicas:
- Gerar projecto TWA com Bubblewrap usando o manifesto publicado e package name confirmado.
- Configurar target SDK 36 ou superior.
- Gerar a chave de assinatura Android num ambiente seguro; não guardar keystore ou passwords no repositório.
- Guardar cópia de segurança offline da chave.
- Configurar os segredos privados no GitHub Actions.
- Obter fingerprint SHA-256 do certificado de assinatura.
- Publicar Digital Asset Links em /.well-known/assetlinks.json com package name e fingerprint exactos.
- Construir AAB assinado.
- Testar em Android real: login, navegação, links externos, uploads de comprovativos, botão voltar, sessão, permissões e rede.
- Confirmar TWA verificada; sem Digital Asset Links válidos, pode abrir como Custom Tab com interface do navegador.

## 8. Privacidade e eliminação de conta

Página publicada: https://importa-angola1.aj6169905.workers.dev/delete-account

A página explica como iniciar um pedido por e-mail e declara que a abertura da página não apaga automaticamente a conta. Ainda é necessário:
- Definir e executar um procedimento operacional para verificar o titular e eliminar conta e dados associados.
- Definir prazo de resposta e comunicar ao utilizador o resultado.
- Identificar dados que eventualmente tenham de ser retidos e fundamento aplicável.
- Publicar Política de Privacidade completa, acessível sem login, na aplicação e na ficha Play Store.
- Preencher Data safety com base no comportamento real e nos SDKs usados.

Não inventar prazos de retenção, entidades legais, partilha de dados ou garantias que ainda não foram confirmadas.

## 9. Funcionalidades e pagamentos — validação antes da produção

A interface actual inclui autenticação, perfil, IMPORTA AI, calculadora, fornecedores, Premium, pedidos de pagamento, Academia, biblioteca, certificados e histórico. A presença de um ecrã não prova que o fluxo esteja operacional ou pronto para utilizadores públicos.

Antes de produção:
- Testar registo, confirmação de e-mail, recuperação de palavra-passe, sessão expirada e logout.
- Testar IMPORTA AI ponta a ponta e limites de utilização.
- Confirmar se o catálogo de fornecedores e Academia contém apenas dados reais publicados.
- Validar submissão, revisão, aprovação e reconciliação de pagamentos.
- Confirmar acesso administrativo e suporte.
- Testar eliminação efectiva dos dados de um utilizador de teste.

## 10. Google Play — requisitos e dependências

- Conta Play Console pessoal verificada e taxa de registo aplicável.
- Ficha da loja: descrição, categoria, contacto, screenshots, ícone e classificação de conteúdo.
- Política de privacidade e formulário Data safety.
- Declarações de anúncios, público-alvo e acesso de revisão.
- Testes internos e teste fechado obrigatório para novas contas pessoais abrangidas.

A documentação oficial consultada indica que Angola suporta registo de programadores, mas não registo de comerciantes. Não assumir que o perfil angolano pode receber pagamentos de aplicações ou configurar todos os produtos Google Play Billing.

Antes de activar compras digitais na versão Play, confirmar a disponibilidade efectiva do Google Play Billing e a política aplicável em Angola. Premium, funcionalidades digitais e cursos dentro da aplicação podem estar sujeitos às regras de pagamentos digitais. Não contornar a política com links ou botões externos sem confirmar uma excepção aplicável.

Estratégia provisória: não activar compras digitais na versão Play até esta análise estar concluída.

## 11. Segurança operacional

- Nunca colocar chaves Supabase service-role, chaves de IA ou chaves privadas de assinatura no frontend ou no repositório.
- Nunca publicar keystore, passwords ou AAB assinado no repositório público.
- Não activar pagamentos reais sem confirmar beneficiário, instruções, comprovativos e reconciliação.
- Não declarar a aplicação invulnerável; realizar testes de segurança e de ponta a ponta antes da produção.

## 12. Próximos passos

1. Adicionar os PNGs oficiais preparados a `public/icons/`, actualizar o manifesto PWA e verificar os recursos servidos em produção.
2. Fechar política de privacidade e procedimento real de eliminação de dados.
3. Gerar o projecto TWA com Bubblewrap num ambiente Android confiável.
4. Criar e guardar a chave de assinatura sob controlo do proprietário; obter o fingerprint correcto.
5. Publicar e validar Digital Asset Links; construir e testar o AAB assinado.
6. Criar/verificar a conta Play Console pessoal e preparar a ficha da loja.
7. Organizar 12 testadores reais para o teste fechado de 14 dias, quando a conta e a versão estiverem prontas.
8. Executar testes exigidos pela Play Console e submeter para revisão.


## Actualização de 05-12-2026

- Arte original 1536 × 1536 recebida e convertida em PNG 192 × 192 e 512 × 512.
- Pacote ZIP com PNGs e manifesto proposto criado fora do repositório para transferência do proprietário.
- Workflow manual `.github/workflows/android-twa-build.yml` revisto para executar Bubblewrap a partir da pasta `android` e usar o `twa-manifest.json` presente nessa pasta.
- A compilação ainda não pode ser executada: falta gerar/rever `android/twa-manifest.json` e configurar os quatro segredos de assinatura.
- Os PNGs oficiais ainda não estão no repositório; o manifesto de produção não foi apontado para ficheiros inexistentes.
- Digital Asset Links permanece bloqueado até existir o certificado SHA-256 real. Não foi criado fingerprint fictício.


## Chave de assinatura — decisão do proprietário (05-12-2026)

Opção confirmada: GitHub Actions Secrets para a compilação e cópia de segurança privada do keystore sob controlo do proprietário.

O workflow foi corrigido para passar o alias de assinatura ao Bubblewrap através de `ANDROID_KEY_ALIAS`. A integração GitHub disponível não permite ao assistente criar ou ler repository secrets. O proprietário deve criar o keystore num ambiente privado, guardar duas cópias de segurança e adicionar manualmente os quatro segredos documentados em `ANDROID_TWA_SETUP.md`.

Estado: decisão e procedimento registados; chave ainda não criada, segredos ainda não configurados e projecto TWA ainda não inicializado. Não executar build até os três pré-requisitos existirem.
