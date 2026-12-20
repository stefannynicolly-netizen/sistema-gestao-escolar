# Sistema de Gestão Escolar

## 1. Descrição do Minimundo

Uma instituição de ensino necessita de um sistema informatizado para gerenciar centralizadamente seus processos acadêmicos, visando resolver problemáticas e desorganizações no controle de matrículas, alocação de turmas e acompanhamento do desempenho de seus discentes.

A instituição oferece diversos Cursos (como Informática e Administração), onde cada curso possui uma carga horária total, um turno de funcionamento e é composto por um conjunto de Disciplinas que compõem sua grade curricular. Cada disciplina tem um nome e carga horária própria, pertencendo obrigatoriamente a apenas um curso.

Para viabilizar as aulas a cada período letivo, são abertas Turmas para as disciplinas. Cada turma é uma oferta prática associada a uma única disciplina e possui definidos o ano/semestre letivo e seu horário de funcionamento. Além disso, cada turma conta com exatamente um Professor responsável alocado para ministrá-la e acontece em uma Sala da instituição (sala de aula, laboratório ou auditório). O sistema mantém os dados dos professores, tais como nome, CPF, e-mail e especialidade.

Os Alunos são cadastrados na instituição com informações essenciais como nome, CPF, data de nascimento e e-mail. Para cursar as disciplinas, o aluno efetua sua Matrícula nas turmas ofertadas. Uma matrícula vincula exclusivamente um aluno a uma determinada turma em uma data específica. Através do registro de matrícula, o sistema realiza o acompanhamento acadêmico do aluno, registrando sua nota final e o total de faltas na respectiva turma. A nota final é resultado das Avaliações (provas, trabalhos e seminários) realizadas pelo aluno ao longo do semestre.

## 2. Contexto da Aplicação

A aplicação atende a comunidade escolar, permitindo a administração do corpo docente e discente, a estruturação da grade curricular, o controle dos espaços físicos e o acompanhamento do desempenho acadêmico.

## 3. Processos Principais

- **Gestão de Pessoas:** cadastro e atualização dos dados de alunos e professores.
- **Organização Acadêmica:** estruturação de cursos, disciplinas e abertura de turmas para cada período letivo, com definição de professor e sala.
- **Matrícula:** inscrição de alunos nas turmas disponíveis.
- **Acompanhamento Escolar:** registro e consulta de avaliações, notas finais e faltas dos alunos.

## 4. Regras de Negócio

- **Cadastro de Alunos:** todo aluno deve ter um cadastro ativo no sistema com dados pessoais válidos para realizar matrículas em turmas;
- **Vínculo da Disciplina ao Curso:** cada disciplina pertence a um único curso específico. Um curso pode ser composto por uma ou várias disciplinas;
- **Oferta de Turmas:** uma disciplina pode dar origem a nenhuma ou a várias turmas ao longo dos períodos letivos, mas cada turma pertence exclusivamente a uma única disciplina;
- **Alocação Docente:** cada turma é ministrada por exatamente um professor responsável. Um professor pode ministrar nenhuma ou várias turmas no período letivo;
- **Vínculo de Matrícula:** um aluno possui de 1 a N registros de matrícula no sistema, e cada registro de matrícula pertence exclusivamente a um único aluno;
- **Composição da Turma:** uma turma é composta por 1 a N matrículas de alunos. Cada matrícula vincula o aluno a apenas uma turma, e um aluno não pode se matricular duas vezes na mesma turma;
- **Histórico Acadêmico:** o registro da matrícula na turma armazena a história acadêmica do aluno, registrando a data da matrícula, sua situação (cursando, aprovado, reprovado ou cancelada), sua nota final e o total de faltas acumuladas;
- **Alocação de Espaço:** cada turma acontece em exatamente uma sala. Uma sala pode sediar nenhuma ou várias turmas;
- **Avaliações:** cada matrícula pode receber nenhuma ou várias avaliações (prova, trabalho ou seminário), e cada avaliação pertence a uma única matrícula. A nota final da matrícula é a média das suas avaliações;
- **Evasão:** alunos que abandonam o curso não têm o cadastro apagado, pois o histórico deve ser mantido; o cadastro apenas é marcado como inativo.

## 5. Sistema de Gestão Escolar no MySQL Workbench

Modelagem e implementação de um banco de dados relacional para o gerenciamento escolar, desenvolvido no MySQL Workbench.

### Características

- **Database:** MySQL 8.0
- **SGBD GUI:** MySQL Workbench

### Diagrama Entidade e Relacionamento (DER)

<img width="1415" height="810" alt="DER" src="https://github.com/user-attachments/assets/eba8e124-7c4f-40bf-8bfc-40599c8d190e" />





### Diagrama Relacional (EER)

Representação visual do diagrama relacional do sistema, com as 8 tabelas, já com as colunas incluídas na manutenção evolutiva (`matricula.situacao` e `aluno.ativo`):

<img width="874" height="509" alt="DIAGRAMA" src="https://github.com/user-attachments/assets/b7560101-fdbd-417e-aa24-c816b9ba21bd" />


### Estrutura das Tabelas

O banco de dados é composto por 8 tabelas interligadas:

| Tabela | Descrição |
|---|---|
| `curso` | Informações dos cursos oferecidos (nome, carga horária total e turno). |
| `sala` | Salas, laboratórios e auditórios da instituição (bloco, capacidade e tipo). |
| `professor` | Cadastro de professores da instituição. |
| `aluno` | Cadastro de alunos (inclui a coluna `ativo`, criada na manutenção evolutiva). |
| `disciplina` | Disciplinas associadas a um curso específico. |
| `turma` | Oferta de uma disciplina em um semestre, com professor, sala e horário. |
| `matricula` | Relaciona os alunos às suas turmas, registrando situação, nota final e faltas. |
| `avaliacao` | Provas, trabalhos e seminários de cada matrícula, que compõem a nota final. |

## 6. Scripts SQL

Os scripts ficam na raiz do repositório:

| Arquivo | Conteúdo |
|---|---|
| [script-ddl.sql](script-ddl.sql) | Criação do banco e das 8 tabelas (PRIMARY KEY, FOREIGN KEY, NOT NULL, UNIQUE, DEFAULT e CHECK) e, no final, a manutenção evolutiva com os `ALTER TABLE` (Etapa 1). |
| [script-dml.sql](script-dml.sql) | Povoamento com narrativa de dados, organizado em cenários, e o saneamento da base com `UPDATE` e `DELETE` (Cenários 8 a 10). |
| [script-dql.sql](script-dql.sql) | Consultas de investigação que antecedem cada `UPDATE` e `DELETE` e os relatórios gerenciais. |

### Ordem de execução

1. `script-ddl.sql` inteiro (cria o banco e já aplica a Etapa 1).
2. `script-dml.sql` até o Cenário 8.
3. Investigações do `script-dql.sql`, seguidas dos Cenários 9 e 10 do `script-dml.sql`.
4. Relatórios da Etapa 3 do `script-dql.sql`, já com a base saneada.

### Cenários do povoamento e da manutenção (DML)

1. **Estrutura da instituição:** cadastro de cursos, disciplinas e salas.
2. **Corpo docente:** cadastro dos professores.
3. **Abertura de turmas:** turmas de 2026/1 com disciplina, professor, sala e horário.
4. **Cadastro dos alunos:** oito alunos cadastrados na semana de acolhimento.
5. **Período de matrículas:** alunos escolhem suas turmas.
6. **Avaliações:** provas e trabalhos ao longo do semestre.
7. **Encerramento do semestre:** cálculo da nota final e lançamento das faltas.
8. **Ocorrências pós-lançamento:** um aluno cadastrado em duplicidade, uma matrícula cancelada e uma avaliação de teste esquecida.
9. **Auditoria e atualização cadastral/operacional:** 8 registros corrigidos com `UPDATE`.
10. **Expurgo de registros inválidos:** 3 registros removidos com `DELETE`, na ordem correta (filha antes da pai).

## 7. Manutenção Evolutiva, Saneamento de Dados e Inteligência de Negócio

### Etapa 1: evolução da estrutura (DDL)

| Tabela | Alteração | Motivo |
|---|---|---|
| `matricula` | nova coluna `situacao` (`Cursando`, `Aprovado`, `Reprovado`, `Cancelada`) | saber em que ponto está cada matrícula e não contar canceladas nos relatórios |
| `aluno` | nova coluna `ativo` (padrão `TRUE`) | marcar evasão sem apagar o histórico do aluno |
| `aluno` | coluna `email` ampliada de `VARCHAR(100)` para `VARCHAR(150)` | comportar o novo padrão de e-mail institucional |

### Etapa 2: investigação e saneamento (DQL + DML)

- **8 `UPDATE`s** em 4 tabelas (`matricula`, `turma`, `aluno` e `professor`), cada um localizado antes por uma consulta de investigação, sem adivinhar IDs.
- **3 `DELETE`s** (avaliação de teste, matrícula cancelada e aluno duplicado), com verificação prévia das dependências nas tabelas filhas.

### Etapa 3: relatórios gerenciais (DQL)

1. **Quadro completo de matrículas:** `INNER JOIN` entre 7 tabelas, com `ORDER BY` em dois critérios.
2. **Disciplinas sem turma:** `LEFT JOIN` com `WHERE ... IS NULL`.
3. **Desempenho por curso:** `INNER JOIN` com `GROUP BY`, usando `COUNT`, `AVG` e `SUM`.

### Consulta de relatório geral

```sql
SELECT
    a.nome AS Aluno,
    c.nome_curso AS Curso,
    d.nome_disciplina AS Disciplina,
    p.nome AS Professor,
    s.nome_sala AS Sala,
    m.nota_final AS Nota,
    m.faltas AS Faltas
FROM matricula m
JOIN aluno a ON m.id_aluno = a.id_aluno
JOIN turma t ON m.id_turma = t.id_turma
JOIN disciplina d ON t.id_disciplina = d.id_disciplina
JOIN curso c ON d.id_curso = c.id_curso
JOIN professor p ON t.id_professor = p.id_professor
JOIN sala s ON t.id_sala = s.id_sala;
```
