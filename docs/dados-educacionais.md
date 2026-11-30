# Dados educacionais locais — implementação inicial

## Ativação e privacidade

A coleta começa desligada em cada execução do jogo. Em **Configurações → Dados educacionais**, a pessoa responsável pode ler o aviso e confirmar a ativação para a sessão atual; a coleta também pode ser interrompida nessa tela. Fechar e reabrir o jogo não a ativa novamente. Nenhum registro de missão é criado antes da ativação, e ações anteriores não são recuperadas retroativamente.

A confirmação é uma declaração de quem está usando o controle: o jogo não verifica identidade, idade, autorização ou a adequação do procedimento ao contexto. Antes de usar com participantes, os responsáveis devem definir finalidade, autorizações, acesso, retenção e exclusão conforme o contexto. O jogo não envia esses dados pela rede. Não solicita nem registra nome, contato, data de nascimento ou respostas livres; usa um identificador aleatório diferente para cada sessão de coleta. Os registros são **pseudônimos**, pois dados de contexto externos ainda podem permitir associação a uma pessoa.

## O que é registrado

No arquivo local, cada sessão tem um identificador aleatório e totais separados para reciclagem, água e energia:

- `started` e `completed`: entradas e conclusões observadas enquanto a coleta estava ativa.
- `attempts`, `correct`, `incorrect`: tentativas registradas; uma ação que falhou por erro de salvamento da partida não é contada como acerto. Ações no modo de treino não são contadas como tentativas.
- `first_try_correct`: acertos sem erro anterior **observado naquela rodada e sessão**. Ações realizadas antes da ativação ou em outra execução não são conhecidas; não representa necessariamente a primeira tentativa da vida do jogador.
- `tutorial_views`: aberturas de demonstração ou repetição de tutorial observadas com a coleta ativa.
- `duration_seconds`: segundos entre a última entrada na missão e sua conclusão observada na mesma execução; inclui tempo em tutoriais e pausas e não soma trechos anteriores à reentrada. Não é uma medição precisa de tempo ativo.

Além dos totais por missão, `progress.initial` registra quantas das três missões já estavam concluídas no momento da autorização, e `progress.latest` acompanha esse total durante a sessão. Esse resumo inicial descreve o estado existente, mas não recupera ações ou horários anteriores. `achievements` contém apenas códigos de medalhas conquistadas depois da ativação: `recycling`, `bag`, `water`, `energy`, `center` e `guardian`. Medalhas anteriores não são atribuídas à sessão. O resumo e os códigos podem tornar os registros mais associados ao contexto da partida e devem ser considerados na avaliação de privacidade.

Os itens usados para calcular primeira tentativa são mantidos apenas em memória durante a sessão; o arquivo contém totais agregados, não a lista de itens nem sequência de ações. Não registra horários absolutos.

## Atividades opcionais

Após ativar a coleta, **Atividades opcionais** oferece três perguntas preliminares sobre papel, água e energia e uma pergunta de satisfação. As atividades podem ser ignoradas ou canceladas sem afetar a partida ou recompensas. A avaliação inicial só está disponível antes de qualquer missão iniciada na sessão de coleta; ela não é necessariamente anterior ao jogo, pois pode haver progresso existente. A final exige as três missões concluídas no progresso e pelo menos uma conclusão observada na sessão de coleta. A satisfação exige uma conclusão observada na sessão. Cada atividade é enviada separadamente e apenas uma vez por sessão.

As respostas ficam em memória até o envio. O arquivo registra somente `assessment.bank_version`, os totais `pre` e `post` de 0 a 3 e a categoria de `satisfaction` (`gostei`, `mais_ou_menos` ou `nao_gostei`); `null` significa não respondido, não zero. Não grava as respostas individuais nem texto livre. O instrumento ainda precisa de revisão pedagógica: usar as mesmas perguntas pode produzir efeito de repetição e os resultados, isoladamente, não comprovam aprendizagem. Perguntas, limites e roteiro de revisão estão em [revisão pedagógica A4](revisao-pedagogica-a4.md).

## Armazenamento, exportação e exclusão

Os registros ficam em `user://educational/metrics.json`, separados do salvamento e das preferências; há cópia anterior e preservação de arquivo danificado quando possível. O limite atual é de 1.000 sessões: ao atingir esse limite, é necessário excluir os dados locais para iniciar outra coleta. Para preservá-los, exporte e copie o JSON para outro local **antes** da exclusão, pois a exclusão remove também as exportações mantidas na pasta do jogo. Não há expiração automática nem criptografia ou controle de acesso próprio; qualquer pessoa com acesso aos arquivos do perfil do computador pode lê-los.

**Exportar JSON** cria uma cópia na mesma pasta local e mostra o caminho completo na tela. CSV ainda não foi implementado. **Excluir dados locais** exige confirmação, desliga a coleta e remove os arquivos de registros, cópias e exportações produzidos pelo jogo nessa pasta, sem apagar a partida. Cópias feitas em outros locais, backups externos e mecanismos do sistema operacional precisam ser tratados separadamente; a exclusão não é uma garantia de apagamento forense.

Se uma gravação educacional falhar, a coleta é desligada e um aviso aparece; a partida continua. Pode haver registros incompletos e o backup pode não conter as últimas ações. Os dados devem ser verificados antes de qualquer análise; os totais não comprovam aprendizagem por si só.

## Compatibilidade

Arquivos educacionais das versões 1 e 2 continuam legíveis, sem inventar campos para sessões anteriores. Ao ativar uma nova sessão, o arquivo passa à versão 3 e preserva as sessões anteriores. Leitores anteriores que aceitam somente as versões 1 ou 1 e 2 bloqueiam a versão 3 em vez de sobrescrevê-la. Para acessar os novos registros, use a versão atual do jogo; mantenha uma cópia protegida antes de voltar a versões anteriores. Essa versão do formato é independente do salvamento da partida. Mudanças futuras nas perguntas requerem preservar a interpretação por versão e a compatibilidade dos arquivos.
