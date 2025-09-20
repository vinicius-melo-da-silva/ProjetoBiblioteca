create database bdBiblioteca;

use bdBiblioteca;

create table Usuarios(
id int primary key auto_increment,
nome varchar(100),
email varchar(100),
senha_hash varchar(255),
role enum ("Bibliotecario","Adm"),
ativo tinyint(1) default 1 ,
criado_Em datetime default current_timestamp);

CREATE TABLE editora (
  id INT PRIMARY KEY AUTO_INCREMENT,
  nome VARCHAR(150) NOT NULL,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP);

CREATE TABLE genero (
  id INT PRIMARY KEY AUTO_INCREMENT,
  nome VARCHAR(100) NOT NULL,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP);

CREATE TABLE autor (
  id INT PRIMARY KEY AUTO_INCREMENT,
  nome VARCHAR(150) NOT NULL,
  criado_em DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP);

create table livros (
id int primary key auto_increment,
titulo varchar (200),
autor int,
editora int,
genero int,
ano int,
isbn varchar (32),
quantidade_total int,
quantidade_disponivel int,
criado_em datetime default current_timestamp);

alter table livros
add constraint fk_livros_autor
foreign key (autor) references autor (id),
add constraint fk_livros_editora
foreign key (editora) references editora (id),
add constraint fk_livros_genero
foreign key (genero) references genero (id);



-- Stored Procedures





DELIMITER $$
-- Procedure para obter um autor pelo ID
DROP PROCEDURE IF EXISTS sp_autor_obter $$
CREATE PROCEDURE sp_autor_obter(IN p_id INT)
BEGIN
    SELECT id, nome, criado_em
    FROM autor
    WHERE id = p_id
    LIMIT 1;
END $$
-- Procedure para obter uma editora pelo ID
DROP PROCEDURE IF EXISTS sp_editora_obter $$
CREATE PROCEDURE sp_editora_obter(IN p_id INT)
BEGIN
    SELECT id, nome, criado_em
    FROM editora
    WHERE id = p_id
    LIMIT 1;
END $$
-- Procedure para obter um gênero pelo ID
DROP PROCEDURE IF EXISTS sp_genero_obter $$
CREATE PROCEDURE sp_genero_obter(IN p_id INT)
BEGIN
    SELECT id, nome, criado_em
    FROM genero
    WHERE id = p_id
    LIMIT 1;
END $$
DELIMITER ;

-- Cadastro de Usuário
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_usuario_criar $$
CREATE PROCEDURE sp_usuario_criar (
    IN p_nome VARCHAR(100),
    IN p_email VARCHAR(100),
    IN p_senha_hash VARCHAR(255),
    IN p_role VARCHAR(20) -- precisa ser varchar, não enum
)
BEGIN
    INSERT INTO Usuarios (nome, email, senha_hash, role, ativo, criado_em)
    VALUES (p_nome, p_email, p_senha_hash, p_role, 1, NOW());
END $$
DELIMITER ;


-- Listar Autor, Editoras e Genero
DELIMITER $$
/* Procedure para listar autores */
DROP PROCEDURE IF EXISTS sp_autor_listar $$
CREATE PROCEDURE sp_autor_listar()
BEGIN
    SELECT id, nome 
    FROM autor 
    ORDER BY nome;
END $$
/* Procedure para listar editoras */
DROP PROCEDURE IF EXISTS sp_editora_listar $$
CREATE PROCEDURE sp_editora_listar()
BEGIN
    SELECT id, nome 
    FROM editora 
    ORDER BY nome;
END $$
/* Procedure para listar gêneros */
DROP PROCEDURE IF EXISTS sp_genero_listar $$
CREATE PROCEDURE sp_genero_listar()
BEGIN
    SELECT id, nome 
    FROM genero 
    ORDER BY nome;
END $$
DELIMITER ;

 -- Cadastrar Autor, Editoras e Genero
 
 DELIMITER $$
/* Procedure para criar uma editora */
DROP PROCEDURE IF EXISTS sp_editora_criar $$
CREATE PROCEDURE sp_editora_criar (
    IN p_nome VARCHAR(150)
)
BEGIN
    INSERT INTO editora (nome)
    VALUES (p_nome);
END $$
/* Procedure para criar um gênero */
DROP PROCEDURE IF EXISTS sp_genero_criar $$
CREATE PROCEDURE sp_genero_criar (
    IN p_nome VARCHAR(100)
)
BEGIN
    INSERT INTO genero (nome)
    VALUES (p_nome);
END $$
/* Procedure para criar um autor */
DROP PROCEDURE IF EXISTS sp_autor_criar $$
CREATE PROCEDURE sp_autor_criar (
    IN p_nome VARCHAR(150)
)
BEGIN
    INSERT INTO autor (nome)
    VALUES (p_nome);
END $$
DELIMITER ;

-- Criar Livros

DELIMITER $$

DROP PROCEDURE IF EXISTS sp_livro_criar $$
CREATE PROCEDURE sp_livro_criar (
    IN p_titulo VARCHAR(200),
    IN p_autor INT,
    IN p_editora INT,
    IN p_genero INT,
    IN p_ano SMALLINT,
    IN p_isbn VARCHAR(32),
    IN p_quantidade INT
)
BEGIN
    INSERT INTO livros (titulo, autor, editora, genero, ano, isbn, quantidade_total, quantidade_disponivel)
    VALUES (p_titulo, p_autor, p_editora, p_genero, p_ano, p_isbn, p_quantidade, p_quantidade);
END $$
DELIMITER ;

-- Listar Livros
DELIMITER $$
DROP PROCEDURE IF EXISTS sp_livro_listar $$
CREATE PROCEDURE sp_livro_listar ()
BEGIN
    SELECT
        l.id,
        l.titulo,
        l.autor,
        a.nome AS autor_nome,
        l.editora,
        e.nome AS editora_nome,
        l.genero,
        g.nome AS genero_nome,
        l.ano,
        l.isbn,
        l.quantidade_total,
        l.quantidade_disponivel,
        l.criado_em
    FROM livros l
    LEFT JOIN autor a ON a.id = l.autor
    LEFT JOIN editora e ON e.id = l.editora
    LEFT JOIN genero g ON g.id = l.genero
    ORDER BY l.titulo;
END $$
DELIMITER ;

DELIMITER $$
DROP PROCEDURE IF EXISTS sp_autor_listar $$
CREATE PROCEDURE sp_autor_listar()
BEGIN
  SELECT id, nome FROM autor ORDER BY nome;
END $$
DELIMITER ;


DELIMITER $$
DROP PROCEDURE IF EXISTS sp_usuario_obter_por_email $$
CREATE PROCEDURE sp_usuario_obter_por_email(IN p_email VARCHAR(100))
BEGIN
  SELECT id, nome, email, senha_hash, role, ativo
  FROM usuarios
  WHERE email = p_email
  LIMIT 1;
END $$
DELIMITER ;


DELIMITER $$

-- 1) Procedure para obter livro por ID
DROP PROCEDURE IF EXISTS sp_livro_obter $$
CREATE PROCEDURE sp_livro_obter(IN p_id INT)
BEGIN
    SELECT id, titulo, autor, editora, genero, ano, isbn,
           quantidade_total, quantidade_disponivel, criado_em
    FROM livros
    WHERE id = p_id
    LIMIT 1;
END $$


-- 2) Procedure para atualizar livro
DROP PROCEDURE IF EXISTS sp_livro_atualizar $$
CREATE PROCEDURE sp_livro_atualizar(
    IN p_id INT,
    IN p_titulo VARCHAR(200),
    IN p_autor INT,
    IN p_editora INT,
    IN p_genero INT,
    IN p_ano SMALLINT,
    IN p_isbn VARCHAR(52),
    IN p_novo_total INT
)
BEGIN
    DECLARE v_disp INT;
    DECLARE v_total INT;

    -- Buscar quantidades atuais
    SELECT quantidade_disponivel, quantidade_total
    INTO v_disp, v_total
    FROM livros
    WHERE id = p_id
    FOR UPDATE;

    -- Atualizar dados do livro
    UPDATE livros
    SET titulo = p_titulo,
        autor = p_autor,
        editora = p_editora,
        genero = p_genero,
        ano = p_ano,
        isbn = p_isbn,
        quantidade_total = p_novo_total,
        quantidade_disponivel = GREATEST(0, LEAST(p_novo_total, v_disp + (p_novo_total - v_total)))
    WHERE id = p_id;
END $$


-- 3) Procedure para excluir livro
DROP PROCEDURE IF EXISTS sp_livro_excluir $$
CREATE PROCEDURE sp_livro_excluir(IN p_id INT)
BEGIN
    DELETE FROM livros WHERE id = p_id;
END $$

DELIMITER ;

-- Inserts

-- Usuarios precisa ser cadastrado pelo programa -- Senha 123456

INSERT INTO editora (nome) VALUES 
('Companhia das Letras'),
('Editora Record'),
('Editora Globo'),
('Rocco'),
('Saraiva');

INSERT INTO genero (nome) VALUES 
('Romance'),
('Ficção Científica'),
('Poesia'),
('Infantil'),
('Drama');

INSERT INTO autor (nome) VALUES 
('Machado de Assis'),
('Clarice Lispector'),
('Jorge Amado'),
('Paulo Coelho'),
('Cecília Meireles');

INSERT INTO livros (titulo, autor, editora, genero, ano, isbn, quantidade_total, quantidade_disponivel) VALUES 
('Dom Casmurro', 1, 1, 1, 1899, '9788535910663', 10, 10),
('A Hora da Estrela', 2, 2, 1, 1977, '9788520923684', 8, 8),
('Capitães da Areia', 3, 3, 5, 1937, '9788520924582', 12, 12),
('O Alquimista', 4, 4, 2, 1988, '9788576653721', 15, 15),
('Romanceiro da Inconfidência', 5, 5, 3, 1953, '9788520924766', 6, 6),
('Memórias Póstumas de Brás Cubas', 1, 1, 1, 1881, '9788535910656', 10, 10),
('Quincas Borba', 1, 2, 1, 1891, '9788535910700', 7, 7),
('Laços de Família', 2, 3, 1, 1960, '9788520921239', 9, 9),
('Dona Flor e Seus Dois Maridos', 3, 4, 5, 1966, '9788535920419', 11, 11),
('Veronika Decide Morrer', 4, 5, 1, 1998, '9788532511016', 13, 13),
('Ou Isto ou Aquilo', 5, 1, 4, 1964, '9788520931146', 5, 5);

select	* from usuarios;
select	* from editora;
select	* from genero;
select	* from autor;
select	* from livros;