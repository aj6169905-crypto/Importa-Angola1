# Central de Automação — activação controlada

## Estado desta entrega
- Interface administrativa e estrutura do Worker preparadas.
- Migração SQL criada, mas ainda não executada no Supabase.
- O handler scheduled existe, mas nenhum Cron Trigger está configurado.
- Nenhum segredo foi incluído no repositório.
- Não publicar esta branch em produção.

## Activação no ambiente de teste
1. Preparar um projecto ou branch isolado de desenvolvimento no Supabase. Não executar esta migração no projecto principal enquanto não existir um ambiente de teste confirmado. Depois, rever e executar o SQL uma única vez nesse ambiente isolado.
2. Configurar `SUPABASE_URL` como variável não secreta no Worker de teste, apontando exclusivamente para o projecto isolado.
3. Configurar `SUPABASE_SERVICE_ROLE_KEY` como Secret no Worker de teste. Nunca colocar a chave no GitHub, HTML, JavaScript do browser ou mensagens.
4. Só depois de confirmar as permissões e o isolamento do Worker de teste, configurar um Cron Trigger de 15 em 15 minutos.
5. Criar tarefas do tipo `health_check`, testar manualmente e confirmar o histórico.

## Limites da fundação
A primeira tarefa só verifica a conectividade REST do Supabase. Não envia mensagens, não altera pagamentos, não aprova utilizadores e não executa código arbitrário. Novos tipos de tarefa exigem implementação e revisão próprias.
