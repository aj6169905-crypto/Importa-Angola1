# Preparação TWA — IMPORTA ANGOLA

Este documento prepara a geração da aplicação Android oficial a partir da PWA publicada. Não contém chaves, passwords ou certificados.

## Valores confirmados

- Nome: IMPORTA ANGOLA
- Nome público do programador: Zungueiro D'Benguela
- Package / Application ID: `ao.importaangola.app`
- Manifesto: https://importa-angola1.aj6169905.workers.dev/manifest.webmanifest
- Origem confiável: https://importa-angola1.aj6169905.workers.dev
- Tecnologia: Trusted Web Activity (TWA) com Bubblewrap
- Formato de submissão: Android App Bundle (AAB)
- Target SDK: API 36 ou superior, sujeito à validação do ambiente de build e às regras Play vigentes na data de submissão.

## Identidade gráfica oficial e estado do ficheiro

A arte original quadrada de 1536 × 1536 px foi recebida nesta sessão. Foram efectivamente gerados PNGs de 192 × 192 (22.848 bytes) e 512 × 512 (100.066 bytes), preservando o enquadramento integral e sem declarar `maskable`. O pacote ZIP com os dois PNGs e um manifesto PWA actualizado foi criado para transferência. Os ficheiros binários ainda não foram carregados para o repositório GitHub; por isso, o manifesto de produção continua a apontar para os SVG provisórios.

Não declarar automaticamente a arte original como `maskable`: uma máscara circular/adaptativa pode cortar partes importantes. A versão maskable, se necessária, deverá ser criada separadamente com zona segura e validada visualmente. Não alterar o manifesto para apontar para ficheiros que ainda não existem.

## Estado de pré-requisitos

- [x] PWA publicada e manifesto acessível.
- [x] Package name confirmado pelo proprietário.
- [x] Nome público do programador confirmado.
- [x] Workflow de compilação Android remota criado (execução manual, sem publicação automática).
- [x] Arte original recebida e convertida para PNG 192 e 512.
- [ ] PNGs oficiais adicionados a `public/icons/` e servidos em produção.
- [x] Declaração `maskable` removida dos SVG provisórios no manifesto do repositório; a produção ainda precisa de confirmação.
- [ ] Projecto TWA gerado a partir do manifesto publicado.
- [ ] Chave de assinatura criada e cópia de segurança guardada pelo proprietário.
- [ ] Segredos de assinatura configurados no GitHub Actions.
- [ ] Certificado SHA-256 de assinatura confirmado.
- [ ] Digital Asset Links publicado e validado.
- [ ] AAB construído e instalado/testado em Android real.
- [ ] Conta Play Console criada e verificada.

## Compilação remota preparada

Foi criado o workflow manual `.github/workflows/android-twa-build.yml`. O comando de build foi ajustado para usar a pasta de trabalho `android` como local do `twa-manifest.json`, conforme a CLI Bubblewrap.

- Só é iniciado manualmente no separador **Actions** do GitHub.
- Não faz deploy, não publica na Play Store e não altera a PWA.
- Exige previamente `android/twa-manifest.json` e os segredos privados abaixo.
- Produz um artefacto AAB com retenção temporária de 7 dias, se todos os pré-requisitos estiverem correctos.
- Remove a cópia temporária do keystore do runner no fim do trabalho.

Segredos necessários em **GitHub → Settings → Secrets and variables → Actions**:

- `ANDROID_KEYSTORE_BASE64`: conteúdo Base64 do keystore privado de upload.
- `ANDROID_KEYSTORE_PASSWORD`: password do keystore.
- `ANDROID_KEY_ALIAS`: alias da chave.
- `ANDROID_KEY_PASSWORD`: password da chave.

Não inserir estes valores em ficheiros, mensagens, issues, código, commits ou variáveis públicas. O workflow ainda não pode ser executado com sucesso enquanto o projecto TWA e os segredos não existirem.

## Procedimento técnico

Executar num computador ou ambiente de build Android confiável, com Node.js, Java/JDK e Android SDK configurados. O proprietário deve conservar controlo e cópia de segurança da chave privada.

1. Instalar Bubblewrap CLI: `npm install -g @bubblewrap/cli`.
2. Criar uma pasta de trabalho privada fora do repositório público.
3. Inicializar a TWA usando o manifesto acima: `bubblewrap init --manifest="https://importa-angola1.aj6169905.workers.dev/manifest.webmanifest"`.
4. Confirmar no assistente o nome IMPORTA ANGOLA, package `ao.importaangola.app`, domínio de produção e target SDK compatível com API 36+.
5. Rever a configuração gerada em `twa-manifest.json`. Não assumir que valores inferidos pelo assistente estão correctos.
6. Criar/seleccionar a chave de assinatura em ambiente seguro. Guardar o keystore e passwords fora do GitHub, Cloudflare, frontend e pastas públicas. Manter duas cópias de segurança seguras sob controlo do proprietário.
7. Configurar os quatro segredos GitHub Actions indicados acima. O workflow recebe a chave apenas durante a compilação.
8. Construir com `bubblewrap build`, usando a chave protegida. Confirmar que o AAB foi produzido e está assinado.
9. Extrair o SHA-256 do certificado exacto que assina a versão distribuída. Se Play App Signing estiver activo, confirmar também o certificado de assinatura de aplicação disponibilizado no Play Console; o certificado de upload pode ser diferente.
10. Só depois publicar `/.well-known/assetlinks.json` com o package name e fingerprint(s) exactos, relação `delegate_permission/common.handle_all_urls`, resposta HTTP 200 e Content-Type `application/json`.
11. Validar a associação Digital Asset Links e testar a TWA num Android real antes de submeter.

## Segurança e bloqueios

- Não criar `assetlinks.json` com fingerprints fictícios, placeholders ou certificados de debug.
- Não guardar keystore, passwords, tokens ou ficheiros de assinatura neste repositório.
- Não activar publicação automática nem fazer upload à Play Store sem aprovação expressa do proprietário.
- O caminho `/.well-known/assetlinks.json` actualmente cai no fallback SPA. A rota/ficheiro dedicado deve ser configurado no Cloudflare depois de o fingerprint real existir.
- O repositório e o Worker são a fonte da PWA; a TWA é apenas o contentor Android e não deve criar uma segunda base de dados.

## Critérios de aceitação

A preparação só pode ser marcada como concluída quando:
- AAB release assinado existe e a assinatura foi verificada.
- Package name é exactamente `ao.importaangola.app`.
- Asset Links responde com JSON válido, sem redirect, e a verificação Android passa.
- A TWA abre em ecrã inteiro e lida correctamente com falha de rede.
- Testes reais cobrem login, sessão, botão voltar, navegação, uploads e ligações externas.
