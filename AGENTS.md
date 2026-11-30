# Instruções do projeto

## Memória persistente

Antes de iniciar qualquer trabalho, leia `palacio-da-memoria/README.md` e `palacio-da-memoria/estado-atual.md`. Consulte os demais registros quando forem relevantes.

Durante e ao terminar cada trabalho, mantenha a memória atualizada:

- Registre em `historico.md` ações, implementações, resultados de verificações e mudanças relevantes, inclusive tentativas malsucedidas e suas correções.
- Registre em `decisoes.md` decisões relevantes, seus motivos, alternativas quando conhecidas e eventuais mudanças de rumo.
- Registre em `problemas.md` erros, causas conhecidas, soluções, situação e pendências. Não apresente hipóteses como fatos.
- Atualize `estado-atual.md` com o estado confirmado, próximos passos e pendências.
- Preserve o histórico: acrescente entradas e indique correções ou decisões substituídas, sem apagar o contexto anterior.
- Use datas no formato AAAA-MM-DD e descreva apenas o que foi observado ou informado; sinalize incertezas. Não registre senhas, tokens, dados pessoais desnecessários ou outros segredos.

Se uma sessão não conseguir atualizar os arquivos, informe essa limitação ao usuário. Estes arquivos orientam futuros agentes que leiam estas instruções; não garantem registro automático por ferramentas ou sessões que não as consultem.

## Validação, testes e impactos

- Em todo trabalho, identifique e avalie os impactos no nível **micro** (comportamento alterado, casos de erro e componentes diretamente envolvidos) e no nível **macro** (integrações, fluxo completo, desempenho, acessibilidade, dados, progressão e demais áreas do projeto que possam ser afetadas).
- Valide e teste o que foi alterado e os impactos identificados, com testes automatizados e verificações manuais adequados ao tipo de mudança. Inclua testes de regressão relevantes e, quando aplicável, verificação visual e execução do fluxo completo. Não apresente revisão de código ou teste indireto como prova de um comportamento que não foi executado.
- Ao encontrar um erro, investigue sua causa, corrija-o dentro do escopo autorizado e repita as verificações pertinentes, incluindo as dos impactos da correção. Registre erros, correções e resultados no Palácio da Memória.
- Se algum teste ou correção não puder ser realizado, registre e informe a limitação, seu impacto e o que falta verificar. Nunca declare uma etapa concluída ou testada sem evidência; indique o alcance real dos testes e quaisquer falhas pendentes.
