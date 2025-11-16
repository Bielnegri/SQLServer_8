CREATE DATABASE Locacao
USE Locacao

CREATE TABLE Cliente(
	Num_Cadastro INT NOT NULL,
	Nome VARCHAR(70) NOT NULL,
	Logradouro VARCHAR(150) NOT NULL, 
	Num INT NOT NULL CHECK(Num >= 0),
	CEP CHAR(8) CHECK(LEN(CEP) = 8),
	PRIMARY KEY(Num_Cadastro)
)

CREATE TABLE Estrela(
	ID INT NOT NULL,
	Nome VARCHAR(50),
	PRIMARY KEY(ID)
)

CREATE TABLE Filme(
	ID INT NOT NULL,
	Titulo VARCHAR(40) NOT NULL,
	Ano	INT CHECK(Ano <= 2021),
	PRIMARY KEY(ID)
)
CREATE TABLE Filme_Estrela(
	ID_Filme INT NOT NULL,
	ID_Estrela INT NOT NULL,
	PRIMARY KEY(ID_Filme, ID_Estrela),
	FOREIGN KEY(ID_Filme) REFERENCES Filme(ID),
	FOREIGN KEY(ID_Estrela) REFERENCES Estrela(ID)
)

CREATE TABLE DVD(
	Num INT NOT NULL,
	Data_Fabricacao DATE NOT NULL CHECK(Data_Fabricacao < GETDATE()),
	ID_Filme INT NOT NULL,
	PRIMARY KEY(Num),
	FOREIGN KEY(ID_Filme) REFERENCES Filme(ID)
)

CREATE TABLE Locacao(
	Num_DVD INT NOT NULL,
	Num_Cadastro_Cliente INT NOT NULL,
	Data_Locacao DATE NOT NULL DEFAULT(GETDATE()),
	Data_Devolucao DATE NOT NULL,
	Valor DECIMAL(7,2) NOT NULL CHECK(Valor >=0),
	PRIMARY KEY(Num_DVD, Num_Cadastro_Cliente, Data_Locacao),
	FOREIGN KEY(Num_DVD) REFERENCES DVD(Num),
	FOREIGN KEY(Num_Cadastro_Cliente) REFERENCES Cliente(Num_Cadastro),
	CONSTRAINT ChecarDatas CHECK(Data_Devolucao > Data_Locacao)
)

ALTER TABLE Estrela ADD Nome_Real VARCHAR(50)

ALTER TABLE Filme ALTER COLUMN Titulo VARCHAR(80)

INSERT INTO Filme(ID, Titulo, Ano)
VALUES 
(1001, 'Whiplash', 2015),
(1002, 'Birdman', 2015),
(1003, 'Interestelar', 2014),
(1004, 'A Culpa é das estrelas', 2014),
(1005, 'Alexandre e o Dia Terrível, Horrível,Espantoso e Horroroso', 2014),
(1006, 'Sing', 2016)

INSERT INTO Estrela(ID, Nome, Nome_Real)
VALUES
(9901, 'Michael Keaton', 'Michael John Douglas'),
(9902, 'Emma Stone', 'Emily Jean Stone'),
(9903, 'Miles Teller', NULL),
(9904, 'Steve Carell', 'Steven John Carell'),
(9905, 'Jennifer Garner', 'Jennifer Anne Garner')

INSERT INTO Filme_Estrela(ID_Filme, ID_Estrela)
VALUES
(1002, 9901),
(1002, 9902),
(1001, 9903),
(1005, 9904),
(1005, 9905)

INSERT INTO DVD(Num, Data_Fabricacao, ID_Filme)
VALUES
(10001, '2020-12-02', 1001),
(10002, '2019-10-18', 1002),
(10003, '2020-04-03', 1003),
(10004, '2020-12-02', 1001),
(10005, '2019-10-18', 1004),
(10006, '2020-04-03', 1002),
(10007, '2020-12-02', 1005),
(10008, '2019-10-18', 1002),
(10009, '2020-04-03', 1003)

INSERT INTO Cliente(Num_Cadastro, Nome, Logradouro, Num, CEP)
VALUES
(5501, 'Matilde Luz', 'Rua Síria', 150, '03086040'),
(5502, 'Carlos Carreiro', 'Rua Bartolomeu Aires', 1250, '04419110'),
(5503, 'Daniel Ramalho', 'Rua Itajutiba', 169, NULL),
(5504, 'Roberta Bento', 'Rua Jayme Von Rosenburg', 36, NULL),
(5505, 'Rosa Cerqueira', 'Rua Arnaldo Simões Pinto', 235, '02917110')

INSERT INTO Locacao(Num_DVD, Num_Cadastro_Cliente, Data_Locacao, Data_Devolucao, Valor)
VALUES
(10001, 5502, '2021-02-18', '2021-02-21', 3.50),
(10009, 5502, '2021-02-18', '2021-02-21', 3.50),
(10002, 5503, '2021-02-18', '2021-02-19', 3.50),
(10002, 5505, '2021-02-20', '2021-02-23', 3.00),
(10004, 5505, '2021-02-20', '2021-02-23', 3.00),
(10005, 5505, '2021-02-20', '2021-02-23', 3.00),
(10001, 5501, '2021-02-24', '2021-02-26', 3.50),
(10008, 5501, '2021-02-24', '2021-02-26', 3.50)

UPDATE Cliente SET CEP = '08411150' WHERE Num_Cadastro = 5503
UPDATE Cliente SET CEP = '02918190' WHERE Num_Cadastro = 5504

UPDATE Locacao SET Valor = 3.25 WHERE Num_Cadastro_Cliente = 5502 AND Data_Locacao = '2021-02-18'

UPDATE Locacao SET Valor = 3.10 WHERE Num_Cadastro_Cliente = 5501 AND Data_Locacao = '2021-02-24'

UPDATE DVD SET Data_Fabricacao = '2019-07-14' WHERE Num = 10005

UPDATE Estrela SET Nome_Real = 'Miles Alexander Teller' WHERE Nome = 'Miles Teller'

DELETE FROM Filme WHERE Titulo = 'Sing'


--Ex1 JOIN
SELECT cl.Num_Cadastro, cl.Nome,
	FORMAT(lc.Data_Locacao, 'dd/MM/yyyy') AS Data_locacao, 
	DATEDIFF(day, Data_Locacao, Data_Devolucao) AS Qtd_dias_alugado,
	fm.Titulo, fm.Ano
FROM Cliente cl INNER JOIN Locacao lc
ON cl.Num_Cadastro = lc.Num_Cadastro_Cliente
INNER JOIN DVD dvd
ON lc.Num_DVD = dvd.Num
INNER JOIN Filme fm
ON dvd.ID_Filme = fm.ID
WHERE cl.Nome LIKE 'Matilde%'

--Ex2 JOIN
SELECT es.Nome, es.Nome_Real,
	fm.Titulo
FROM Estrela es INNER JOIN Filme_Estrela fe
ON es.ID = fe.ID_Estrela
INNER JOIN Filme fm
ON fe.ID_Filme = fm.ID
WHERE fm.ano = 2015

--Ex3 JOIN
SELECT fm.Titulo,
	FORMAT(dvd.Data_Fabricacao, 'dd/MM/yyyy') AS Data_Fabricacao_DVD,
	CASE WHEN YEAR(GETDATE()) - fm.Ano > 6
		THEN 
			CAST(YEAR(GETDATE()) - fm.Ano AS VARCHAR) + ' anos'
		ELSE
			CAST(YEAR(GETDATE()) - fm.Ano AS VARCHAR)
	END AS Diff_Anos
FROM Filme fm INNER JOIN DVD dvd
ON fm.ID = dvd.ID_Filme

--Ex1 AGREGAÇÃO
SELECT cl.Num_Cadastro, cl.Nome,
	fm.Titulo,
	dvd.Data_Fabricacao,
	lc.Valor
FROM Cliente cl INNER JOIN Locacao lc
ON cl.Num_Cadastro = lc.Num_Cadastro_Cliente
INNER JOIN DVD dvd 
ON lc.Num_DVD = dvd.Num
INNER JOIN Filme fm
ON dvd.ID_Filme = fm.ID
WHERE dvd.Data_Fabricacao IN
(
	SELECT MAX(Data_Fabricacao) AS Maior_Data
	FROM DVD
)

--Ex2 AGREGAÇÃO
SELECT cl.Num_Cadastro, cl.Nome,
	FORMAT(lc.Data_Locacao, 'dd/MM/yyyy') AS Data_Locacao,
	COUNT(cl.Num_Cadastro) AS Qtd
FROM Cliente cl INNER JOIN Locacao lc
ON cl.Num_Cadastro = lc.Num_Cadastro_Cliente
INNER JOIN DVD dvd 
ON lc.Num_DVD = dvd.Num
GROUP BY cl.Num_Cadastro, cl.Nome, lc.Data_Locacao

--Ex3 AGREGAÇÃO
SELECT cl.Num_Cadastro, cl.Nome,
	FORMAT(lc.Data_Locacao, 'dd/MM/yyyy') AS Data_Locacao,
	SUM(lc.Valor) AS Valor_Total
FROM Cliente cl INNER JOIN Locacao lc
ON cl.Num_Cadastro = lc.Num_Cadastro_Cliente
INNER JOIN DVD dvd 
ON lc.Num_DVD = dvd.Num
GROUP BY cl.Num_Cadastro, cl.Nome, lc.Data_Locacao

--Ex4 AGREGAÇÃO
SELECT DISTINCT cl.Num_Cadastro, cl.Nome,
	cl.Logradouro + ' ' + CAST(cl.Num AS VARCHAR) AS Endereco,
	FORMAT(lc.Data_Locacao, 'dd/MM/yyyy') AS Data_Locacao
FROM Cliente cl INNER JOIN Locacao lc
ON cl.Num_Cadastro = lc.Num_Cadastro_Cliente
GROUP BY cl.Num_Cadastro, cl.Nome, cl.Logradouro, cl.Num, lc.Data_Locacao
HAVING COUNT(cl.Num_Cadastro) > 2
