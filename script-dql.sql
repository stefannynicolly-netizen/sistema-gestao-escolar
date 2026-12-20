-- =========================================================================
-- SISTEMA DE GESTÃO ESCOLAR - SCRIPT DQL (Consultas, Investigação e Relatórios)
-- SGBD: MySQL 8.0 (MySQL Workbench)
--
-- Como eu executei (a ordem importa!): rodei cada investigação ANTES do
-- comando do DML correspondente, por isso os resultados mostram os dados
-- como estavam "antes" da alteração:
--   1) script-ddl.sql inteiro (inclui a Etapa 1, com os ALTER TABLE)
--   2) script-dml.sql até o Cenário 8
--   3) as investigações da Etapa 2 (abaixo) e depois os Cenários 9 e 10
--   4) os relatórios da Etapa 3, já com a base saneada
-- =========================================================================

USE sistema_gestao_escolar;

-- =========================================================================
-- INVESTIGAÇÃO PARA SANEAMENTO (UPDATES)
-- =========================================================================

-- -------------------------------------------------------------------------
-- 2A.1 Matrículas ainda "Cursando" nas turmas da professora Ana Paula
-- O diário das turmas dela (Programação Web e Lógica de Programação) já
-- foi fechado e a nota final está lançada, mas a situação das matrículas
-- continua no valor padrão 'Cursando'.
-- Regra: nota final >= 6,00 vira 'Aprovado' e abaixo de 6,00 vira 'Reprovado'.
-- -------------------------------------------------------------------------
SELECT m.id_matricula, a.nome AS aluno, d.nome_disciplina AS disciplina,
       m.nota_final, m.faltas, m.situacao
FROM matricula m
INNER JOIN aluno a      ON m.id_aluno = a.id_aluno
INNER JOIN turma t      ON m.id_turma = t.id_turma
INNER JOIN disciplina d ON t.id_disciplina = d.id_disciplina
INNER JOIN professor p  ON t.id_professor = p.id_professor
WHERE p.nome = 'ANA PAULA RIBEIRO'
  AND m.situacao = 'Cursando'
  AND m.nota_final IS NOT NULL
ORDER BY m.id_matricula;
-- Resultado encontrado:
-- +--------------+-----------------------+--------------------------+------------+--------+----------+
-- | id_matricula | aluno                 | disciplina               | nota_final | faltas | situacao |
-- +--------------+-----------------------+--------------------------+------------+--------+----------+
-- |            2 | Carlos Eduardo Silva  | PROGRAMAÇÃO WEB          |       9.00 |      0 | Cursando |
-- |            5 | João Pedro Santos     | LÓGICA DE PROGRAMAÇÃO    |       7.00 |      2 | Cursando |
-- |            8 | Lucas Gabriel Lima    | PROGRAMAÇÃO WEB          |       5.50 |      8 | Cursando |
-- |           12 | Rafael Henrique Souza | LÓGICA DE PROGRAMAÇÃO    |       7.50 |      1 | Cursando |
-- +--------------+-----------------------+--------------------------+------------+--------+----------+

-- -------------------------------------------------------------------------
-- 2A.2 Turmas com horário que não combina com o turno do curso
-- Matutino tem aula às 08:00, Vespertino às 13:30 e Noturno às 19:00
-- (curso Integral não tem restrição). Essa consulta mostra quem foge disso.
-- -------------------------------------------------------------------------
SELECT t.id_turma, d.nome_disciplina AS disciplina, c.nome_curso AS curso,
       c.turno AS turno_do_curso, t.horario
FROM turma t
INNER JOIN disciplina d ON t.id_disciplina = d.id_disciplina
INNER JOIN curso c      ON d.id_curso = c.id_curso
WHERE (c.turno = 'Matutino'   AND t.horario NOT LIKE '% 08:00%')
   OR (c.turno = 'Vespertino' AND t.horario NOT LIKE '% 13:30%')
   OR (c.turno = 'Noturno'    AND t.horario NOT LIKE '% 19:00%');
-- Resultado encontrado:
-- +----------+-------------------------+-----------------------------------+----------------+----------------------+
-- | id_turma | disciplina              | curso                             | turno_do_curso | horario              |
-- +----------+-------------------------+-----------------------------------+----------------+----------------------+
-- |        5 | REDES DE COMPUTADORES I | TÉCNICO EM REDES DE COMPUTADORES  | Matutino       | QUINTA 13:30 - 17:30 |
-- +----------+-------------------------+-----------------------------------+----------------+----------------------+

-- -------------------------------------------------------------------------
-- 2A.3 Alunos ativos com muitas faltas (10 ou mais somando as matrículas)
-- Pela regra da secretaria, 10 faltas indicam evasão e o cadastro deve ser
-- marcado como inativo (usando a coluna 'ativo' criada na Etapa 1).
-- -------------------------------------------------------------------------
SELECT a.id_aluno, a.nome, a.ativo, SUM(m.faltas) AS total_faltas
FROM aluno a
INNER JOIN matricula m ON a.id_aluno = m.id_aluno
WHERE a.ativo = TRUE
GROUP BY a.id_aluno, a.nome, a.ativo
HAVING SUM(m.faltas) >= 10;
-- Resultado encontrado:
-- +----------+--------------------+-------+--------------+
-- | id_aluno | nome               | ativo | total_faltas |
-- +----------+--------------------+-------+--------------+
-- |        5 | Lucas Gabriel Lima |     1 |           12 |
-- +----------+--------------------+-------+--------------+

-- -------------------------------------------------------------------------
-- 2A.4 Aluna que pediu para trocar o e-mail
-- A Mariana Alves Rocha (CPF 666.666.666-66) pediu para atualizar o e-mail
-- para o novo padrão institucional. Procurei pelo CPF para descobrir o ID.
-- -------------------------------------------------------------------------
SELECT id_aluno, nome, cpf, email
FROM aluno
WHERE cpf = '666.666.666-66';
-- Resultado encontrado:
-- +----------+---------------------+----------------+-------------------------+
-- | id_aluno | nome                | cpf            | email                   |
-- +----------+---------------------+----------------+-------------------------+
-- |        6 | Mariana Alves Rocha | 666.666.666-66 | mariana.rocha@email.com |
-- +----------+---------------------+----------------+-------------------------+

-- -------------------------------------------------------------------------
-- 2A.5 Professor com nome incompleto (parecido com o de um aluno)
-- Um professor cadastrado com nome curto pode ser confundido com um aluno.
-- A consulta procura professores cujo nome é o começo do nome de algum aluno.
-- -------------------------------------------------------------------------
SELECT p.id_professor, p.nome AS professor, a.id_aluno, a.nome AS aluno_homonimo
FROM professor p
CROSS JOIN aluno a
WHERE a.nome LIKE CONCAT(p.nome, ' %');
-- Resultado encontrado:
-- +--------------+----------------+----------+-------------------------+
-- | id_professor | professor      | id_aluno | aluno_homonimo          |
-- +--------------+----------------+----------+-------------------------+
-- |            2 | MARIA FERNANDA |        2 | Maria Fernanda Oliveira |
-- +--------------+----------------+----------+-------------------------+


-- =========================================================================
-- INVESTIGAÇÃO PARA EXPURGO (DELETES)
-- Objetivo: achar 3 registros inválidos (um duplicado, um cancelado e um
-- de teste) e conferir se alguma tabela filha depende deles antes de apagar.
-- =========================================================================

-- -------------------------------------------------------------------------
-- 2B.1 Alunos cadastrados em duplicidade (mesmo nome aparecendo mais de uma vez)
-- -------------------------------------------------------------------------
SELECT id_aluno, nome, cpf, data_nascimento, email, ativo
FROM aluno
WHERE nome IN (SELECT nome FROM aluno GROUP BY nome HAVING COUNT(*) > 1)
ORDER BY nome, id_aluno;
-- Resultado encontrado:
-- +----------+--------------------+----------------+-----------------+-----------------------------+-------+
-- | id_aluno | nome               | cpf            | data_nascimento | email                       | ativo |
-- +----------+--------------------+----------------+-----------------+-----------------------------+-------+
-- |        3 | João Pedro Santos  | 333.333.333-33 | 2003-07-10      | joao.pedro@email.com        |     1 |
-- |        9 | João Pedro Santos  | 333.333.333-34 | 2003-07-10      | joao.pedro.santos@email.com |     1 |
-- +----------+--------------------+----------------+-----------------+-----------------------------+-------+

-- -------------------------------------------------------------------------
-- 2B.2 Quantas matrículas cada um dos duplicados tem (tabela filha: matricula)
-- Só dá para apagar sem perder histórico o cadastro que não tem matrículas.
-- -------------------------------------------------------------------------
SELECT a.id_aluno, a.nome, COUNT(m.id_matricula) AS qtd_matriculas
FROM aluno a
LEFT JOIN matricula m ON a.id_aluno = m.id_aluno
WHERE a.nome IN (SELECT nome FROM aluno GROUP BY nome HAVING COUNT(*) > 1)
GROUP BY a.id_aluno, a.nome
ORDER BY a.id_aluno;
-- Resultado encontrado:
-- +----------+--------------------+----------------+
-- | id_aluno | nome               | qtd_matriculas |
-- +----------+--------------------+----------------+
-- |        3 | João Pedro Santos  |              2 |
-- |        9 | João Pedro Santos  |              0 |
-- +----------+--------------------+----------------+
-- Conclusão: o aluno 9 é o duplicado e não tem nenhuma matrícula, então pode ser apagado direto.

-- -------------------------------------------------------------------------
-- 2B.3 Matrículas canceladas e quantas avaliações dependem delas (tabela filha: avaliacao)
-- -------------------------------------------------------------------------
SELECT m.id_matricula, a.nome AS aluno, d.nome_disciplina AS disciplina,
       m.situacao, COUNT(av.id_avaliacao) AS qtd_avaliacoes
FROM matricula m
INNER JOIN aluno a      ON m.id_aluno = a.id_aluno
INNER JOIN turma t      ON m.id_turma = t.id_turma
INNER JOIN disciplina d ON t.id_disciplina = d.id_disciplina
LEFT JOIN avaliacao av  ON av.id_matricula = m.id_matricula
WHERE m.situacao = 'Cancelada'
GROUP BY m.id_matricula, a.nome, d.nome_disciplina, m.situacao;
-- Resultado encontrado:
-- +--------------+-------------------+---------------------+-----------+----------------+
-- | id_matricula | aluno             | disciplina          | situacao  | qtd_avaliacoes |
-- +--------------+-------------------+---------------------+-----------+----------------+
-- |           16 | Ana Beatriz Costa | GESTÃO EMPRESARIAL  | Cancelada |              1 |
-- +--------------+-------------------+---------------------+-----------+----------------+

-- -------------------------------------------------------------------------
-- 2B.4 Avaliação que ficou presa nessa matrícula cancelada (era um teste)
-- -------------------------------------------------------------------------
SELECT av.id_avaliacao, av.tipo, av.data_avaliacao, av.nota, av.id_matricula
FROM avaliacao av
INNER JOIN matricula m ON av.id_matricula = m.id_matricula
WHERE m.situacao = 'Cancelada';
-- Resultado encontrado:
-- +--------------+-------+----------------+------+--------------+
-- | id_avaliacao | tipo  | data_avaliacao | nota | id_matricula |
-- +--------------+-------+----------------+------+--------------+
-- |           31 | Prova | 2026-04-14     | 0.00 |           16 |
-- +--------------+-------+----------------+------+--------------+

-- ORDEM DE EXCLUSÃO (a filha sempre antes da pai, para não quebrar a
-- integridade referencial):
--   1º) avaliacao (id_avaliacao = 31): depende da matrícula 16
--   2º) matricula (id_matricula = 16): depende do aluno e da turma
--   3º) aluno (id_aluno = 9): o duplicado, que não tem dependências


-- =========================================================================
-- ETAPA 3 — RELATÓRIOS GERENCIAIS (rodados depois do saneamento da base)
-- =========================================================================

-- -------------------------------------------------------------------------
-- 3.1 INNER JOIN + ORDER BY
-- Pergunta de negócio: como estão todas as matrículas (aluno, curso,
-- disciplina, professor e sala)? Mostro das mais recentes para as mais
-- antigas e, quando a data é a mesma, da maior nota para a menor.
-- -------------------------------------------------------------------------
SELECT m.data_matricula, a.nome AS aluno, c.nome_curso AS curso,
       d.nome_disciplina AS disciplina, p.nome AS professor,
       s.nome_sala AS sala, m.situacao, m.nota_final
FROM matricula m
INNER JOIN aluno a      ON m.id_aluno = a.id_aluno
INNER JOIN turma t      ON m.id_turma = t.id_turma
INNER JOIN disciplina d ON t.id_disciplina = d.id_disciplina
INNER JOIN curso c      ON d.id_curso = c.id_curso
INNER JOIN professor p  ON t.id_professor = p.id_professor
INNER JOIN sala s       ON t.id_sala = s.id_sala
ORDER BY m.data_matricula DESC, m.nota_final DESC;
-- Resultado encontrado:
-- +----------------+-------------------------+-----------------------------------+--------------------------+------------------------+--------------------------------+-----------+------------+
-- | data_matricula | aluno                   | curso                             | disciplina               | professor              | sala                           | situacao  | nota_final |
-- +----------------+-------------------------+-----------------------------------+--------------------------+------------------------+--------------------------------+-----------+------------+
-- | 2026-02-05     | Juliana Mendes Castro   | TÉCNICO EM ADMINISTRAÇÃO          | GESTÃO EMPRESARIAL       | MARIA FERNANDA PEREIRA | SALA 101                       | Cursando  |       9.00 |
-- | 2026-02-05     | Juliana Mendes Castro   | TÉCNICO EM CONTABILIDADE          | CONTABILIDADE GERAL      | PATRÍCIA LIMA          | SALA 102                       | Cursando  |       8.00 |
-- | 2026-02-05     | Rafael Henrique Souza   | TÉCNICO EM INFORMÁTICA            | LÓGICA DE PROGRAMAÇÃO    | ANA PAULA RIBEIRO      | LABORATÓRIO DE INFORMÁTICA 2   | Aprovado  |       7.50 |
-- | 2026-02-04     | Rafael Henrique Souza   | TÉCNICO EM INFORMÁTICA            | BANCO DE DADOS           | CARLOS SILVA           | LABORATÓRIO DE INFORMÁTICA 1   | Cursando  |       9.00 |
-- | 2026-02-04     | Mariana Alves Rocha     | TÉCNICO EM CONTABILIDADE          | CONTABILIDADE GERAL      | PATRÍCIA LIMA          | SALA 102                       | Cursando  |       8.00 |
-- | 2026-02-04     | Lucas Gabriel Lima      | TÉCNICO EM REDES DE COMPUTADORES  | REDES DE COMPUTADORES I  | ROBERTO ALMEIDA        | LABORATÓRIO DE INFORMÁTICA 1   | Cursando  |       6.00 |
-- | 2026-02-03     | Ana Beatriz Costa       | TÉCNICO EM INFORMÁTICA            | BANCO DE DADOS           | CARLOS SILVA           | LABORATÓRIO DE INFORMÁTICA 1   | Cursando  |       9.50 |
-- | 2026-02-03     | Ana Beatriz Costa       | TÉCNICO EM REDES DE COMPUTADORES  | REDES DE COMPUTADORES I  | ROBERTO ALMEIDA        | LABORATÓRIO DE INFORMÁTICA 1   | Cursando  |       9.50 |
-- | 2026-02-03     | Lucas Gabriel Lima      | TÉCNICO EM INFORMÁTICA            | PROGRAMAÇÃO WEB          | ANA PAULA RIBEIRO      | LABORATÓRIO DE INFORMÁTICA 2   | Reprovado |       5.50 |
-- | 2026-02-02     | Maria Fernanda Oliveira | TÉCNICO EM ADMINISTRAÇÃO          | GESTÃO EMPRESARIAL       | MARIA FERNANDA PEREIRA | SALA 101                       | Cursando  |       8.00 |
-- | 2026-02-02     | Maria Fernanda Oliveira | TÉCNICO EM CONTABILIDADE          | CONTABILIDADE GERAL      | PATRÍCIA LIMA          | SALA 102                       | Cursando  |       7.00 |
-- | 2026-02-02     | João Pedro Santos       | TÉCNICO EM INFORMÁTICA            | LÓGICA DE PROGRAMAÇÃO    | ANA PAULA RIBEIRO      | LABORATÓRIO DE INFORMÁTICA 2   | Aprovado  |       7.00 |
-- | 2026-02-02     | João Pedro Santos       | TÉCNICO EM INFORMÁTICA            | BANCO DE DADOS           | CARLOS SILVA           | LABORATÓRIO DE INFORMÁTICA 1   | Cursando  |       6.50 |
-- | 2026-02-01     | Carlos Eduardo Silva    | TÉCNICO EM INFORMÁTICA            | PROGRAMAÇÃO WEB          | ANA PAULA RIBEIRO      | LABORATÓRIO DE INFORMÁTICA 2   | Aprovado  |       9.00 |
-- | 2026-02-01     | Carlos Eduardo Silva    | TÉCNICO EM INFORMÁTICA            | BANCO DE DADOS           | CARLOS SILVA           | LABORATÓRIO DE INFORMÁTICA 1   | Cursando  |       8.50 |
-- +----------------+-------------------------+-----------------------------------+--------------------------+------------------------+--------------------------------+-----------+------------+

-- -------------------------------------------------------------------------
-- 3.2 LEFT JOIN + WHERE ... IS NULL
-- Pergunta de negócio: quais disciplinas da grade ainda não tiveram
-- nenhuma turma aberta? São as que estão paradas, sem uso.
-- -------------------------------------------------------------------------
SELECT c.nome_curso AS curso, d.nome_disciplina AS disciplina_sem_turma,
       d.carga_horaria
FROM curso c
LEFT JOIN disciplina d ON d.id_curso = c.id_curso
LEFT JOIN turma t      ON t.id_disciplina = d.id_disciplina
WHERE t.id_turma IS NULL
ORDER BY c.nome_curso, d.nome_disciplina;
-- Resultado encontrado:
-- +-----------------------------+----------------------+---------------+
-- | curso                       | disciplina_sem_turma | carga_horaria |
-- +-----------------------------+----------------------+---------------+
-- | TÉCNICO EM ADMINISTRAÇÃO    | MARKETING            |            40 |
-- | TÉCNICO EM LOGÍSTICA        | GESTÃO DE ESTOQUES   |            60 |
-- +-----------------------------+----------------------+---------------+

-- -------------------------------------------------------------------------
-- 3.3 INNER JOIN + GROUP BY + funções de agregação
-- Pergunta de negócio: como cada curso está indo em número de matrículas,
-- média de notas e total de faltas? Ordenei da maior média para a menor.
-- -------------------------------------------------------------------------
SELECT c.nome_curso AS curso,
       COUNT(m.id_matricula)   AS total_matriculas,
       ROUND(AVG(m.nota_final), 2) AS media_nota,
       SUM(m.faltas)           AS total_faltas
FROM curso c
INNER JOIN disciplina d ON d.id_curso = c.id_curso
INNER JOIN turma t      ON t.id_disciplina = d.id_disciplina
INNER JOIN matricula m  ON m.id_turma = t.id_turma
GROUP BY c.id_curso, c.nome_curso
ORDER BY media_nota DESC, total_matriculas DESC;
-- Resultado encontrado:
-- +-----------------------------------+------------------+------------+--------------+
-- | curso                             | total_matriculas | media_nota | total_faltas |
-- +-----------------------------------+------------------+------------+--------------+
-- | TÉCNICO EM ADMINISTRAÇÃO          |                2 |       8.50 |            4 |
-- | TÉCNICO EM INFORMÁTICA            |                8 |       7.81 |           19 |
-- | TÉCNICO EM REDES DE COMPUTADORES  |                2 |       7.75 |            4 |
-- | TÉCNICO EM CONTABILIDADE          |                3 |       7.67 |            3 |
-- +-----------------------------------+------------------+------------+--------------+
