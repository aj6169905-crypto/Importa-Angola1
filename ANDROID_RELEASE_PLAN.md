# Plano de lançamento Android — IMPORTA ANGOLA
**Actualizado:** 11 de Dezembro de 2026

## Estado actual

- **PWA de produção:** publicada em https://importa-angola1.aj6169905.workers.dev
- **Painel administrativo:** https://importa-angola1.aj6169905.workers.dev/admin.html
- **Backend:** Supabase Auth e PostgreSQL; o projecto correcto está ACTIVE_HEALTHY.
- **Versão web:** release 1.0.1 integrada em `main` e publicada no Cloudflare.
- **Aplicação Android principal:** package `ao.importaangola.app`, versionCode 2 / versionName 1.0.1.
- **Aplicação Android administrativa:** package `ao.importaangola.admin`, versionCode 2 / versionName 1.0.1.
- **Assinatura:** o workflow confirmou a presença dos quatro GitHub Actions Secrets e conseguiu gerar o pacote administrativo assinado.
- **Build administrativo:** concluído com sucesso; APK e AAB carregados como artefactos temporários do GitHub Actions (run 48838030667).
- **Build principal:** concluído com sucesso após corrigir o ícone TWA para SVG (run 48838161528); APK e AAB assinados carregados como artefactos temporários.
- **Google Play:** ainda não houve submissão nem publicação. A versão APK destina-se primeiro à instalação e teste directo. O APK principal foi extraído e a assinatura/certificado foi verificada localmente; o SHA-256 do certificado coincide exactamente com o Digital Asset Links publicado.

## Arquitectura preservada

- PWA e ficheiros públicos: Cloudflare Workers.
- Autenticação, base de dados e Storage: Supabase.
- Android: Trusted Web Activity (TWA) criada com Bubblewrap.
- A aplicação Android usa a mesma aplicação web e os mesmos dados; não existe uma segunda base de dados.

## Instalação e Digital Asset Links

O ficheiro de produção `/.well-known/assetlinks.json` foi publicado e verificado por leitura externa. Os dois APKs foram assinados com o mesmo certificado e o fingerprint extraído de ambos coincide exactamente com o ficheiro publicado. Contém os dois package names:
- `ao.importaangola.app`
- `ao.importaangola.admin`

Ambos usam o fingerprint SHA-256 do certificado de assinatura configurado no GitHub Actions:
`1D:70:5A:1E:9F:B1:0A:7F:EF:2D:8E:83:97:79:DF:ED:62:9C:D7:25:22:52:AB:A1:26:0D:E6:22:33:E7:91:68`

O manifesto PWA de produção responde correctamente e apresenta IMPORTA ANGOLA, idioma pt-AO, modo standalone e ícones SVG/PNG. O TWA principal usa o ícone SVG publicado porque a tentativa com PNG directo no Bubblewrap devolveu um erro de MIME; o PNG continua disponível no manifesto PWA.

## Compilação Android

Os workflows estão preparados para:
- Android SDK / target API 36.
- Bubblewrap CLI 1.28.1.
- APK assinado para instalação directa.
- AAB assinado para futura submissão na Google Play.
- Retenção temporária dos artefactos por 7 dias.
- Remoção do keystore temporário no fim do build.

Os segredos privados foram validados pelo workflow; não são lidos nem expostos no chat ou no repositório.

## Funcionalidades web incluídas na versão publicada

- Registo, autenticação e sessão Supabase.
- IMPORTA AI com limite gratuito de 3 consultas por dia.
- Calculadoras de importação, câmbio manual, lucro e preço ideal.
- Catálogo de fornecedores e produtos com submissão e moderação.
- Favoritos de fornecedores, produtos e conteúdos da Academia.
- Premium e pedidos de pagamento por transferência bancária / Multicaixa Express.
- Academia Zungueiro D’Benguela: e-books, cursos, formações presenciais, biblioteca e certificados.
- Histórico de cálculos e perfil.
- Painel administrativo e centro de revisão de fornecedores/produtos.

A existência de um ecrã não prova, por si só, que todos os fluxos autenticados estejam testados em dispositivo real.

## Estado do Supabase verificado

- Projecto `Importa-Angola`: ACTIVE_HEALTHY.
- Dois perfis e duas atribuições administrativas.
- Um fornecedor aprovado.
- Nenhum produto de fornecedor publicado ainda.
- Quatro planos Premium.
- Nenhuma compra, inscrição ou certificado da Academia registado.
- Tabelas de favoritos e preços estruturados existem; RLS está activo e as políticas de favoritos limitam a consulta ao próprio utilizador e a inserção a conteúdo aprovado.
- Buckets `premium-proofs` e `academy-private` são privados.
- O verificador de segurança não reportou achados críticos. Existem avisos de optimização/permissões de funções SECURITY DEFINER que devem continuar sob revisão; não se desactivou RLS nem se abriu o acesso público para facilitar o trabalho.

## Limitações ainda a validar

1. Teste real de login, recuperação de palavra-passe e sessão no Android.
2. Teste autenticado de gravação do perfil, favoritos, histórico e uploads.
3. Teste completo de submissão/aprovação de produto de fornecedor.
4. Teste de compra, aprovação de pagamento e libertação de conteúdo da Academia.
5. Teste de Premium e renovação.
6. Teste do IMPORTA AI com utilizador real e confirmação da quota 3/dia.
7. Política de Privacidade completa, formulário Data safety e processo operacional de eliminação de conta.
8. Regras da Google Play para pagamentos digitais e conta de programador em Angola.
9. Para contas pessoais novas, organizar o teste fechado exigido pela Google antes de solicitar acesso à produção.

## Critério de conclusão

A versão será considerada pronta para instalação quando o APK principal assinado estiver disponível, a assinatura e o package name forem confirmados, e a instalação/abertura forem verificadas num Android real. A submissão à Google Play é uma etapa separada e não será declarada concluída apenas por existir um AAB.
