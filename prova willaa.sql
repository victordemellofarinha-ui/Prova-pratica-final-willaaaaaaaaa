
CREATE TABLE jogadores (
    id SERIAL PRIMARY KEY,
    nickname VARCHAR(50) NOT NULL UNIQUE,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha TEXT NOT NULL,
    ativo BOOLEAN NOT NULL DEFAULT TRUE,
    banido BOOLEAN NOT NULL DEFAULT FALSE
);

CREATE TABLE modalidades (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(50) NOT NULL UNIQUE,
    categoria VARCHAR(50) NOT NULL
);

CREATE TABLE torneios (
    id SERIAL PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    data_inicio DATE NOT NULL,
    data_fim DATE NOT NULL,
    CHECK (data_fim >= data_inicio)
);

CREATE TABLE partidas (
    id SERIAL PRIMARY KEY,
    jogador_id INT NOT NULL REFERENCES jogadores(id),
    modalidade_id INT NOT NULL REFERENCES modalidades(id),
    torneio_id INT NOT NULL REFERENCES torneios(id),
    titulo VARCHAR(100) NOT NULL,
    data_agendada TIMESTAMP NOT NULL,
    data_criacao TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'Agendada',
    CHECK (status IN ('Agendada', 'Em andamento', 'Finalizada', 'Cancelada'))
);

CREATE TABLE historico_partidas (
    id SERIAL PRIMARY KEY,
    partida_id INT NOT NULL REFERENCES partidas(id),
    acao VARCHAR(50) NOT NULL,
    descricao TEXT NOT NULL,
    data_evento TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
);




CREATE OR REPLACE FUNCTION fn_validar_partida()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
    jogador_ativo BOOLEAN;
    jogador_banido BOOLEAN;
BEGIN

    SELECT ativo, banido
    INTO jogador_ativo, jogador_banido
    FROM jogadores
    WHERE id = NEW.jogador_id;

    IF NOT FOUND THEN
        RAISE EXCEPTION 'Jogador não encontrado!';
    END IF;

    IF jogador_ativo = FALSE OR jogador_banido = TRUE THEN
        RAISE EXCEPTION
        'Não é permitido cadastrar partidas para jogadores inativos ou banidos!';
    END IF;

    NEW.data_criacao := CURRENT_TIMESTAMP;

    RETURN NEW;

END;
$$;




CREATE TRIGGER trg_validar_partida
BEFORE INSERT ON partidas
FOR EACH ROW
EXECUTE FUNCTION fn_validar_partida();




CREATE OR REPLACE FUNCTION fn_registrar_historico()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN

    INSERT INTO historico_partidas
    (partida_id, acao, descricao)
    VALUES (
        NEW.id,
        'Criação',
        'Nova partida cadastrada: ' || NEW.titulo
    );

    RETURN NEW;

END;
$$;




CREATE TRIGGER trg_registrar_historico
AFTER INSERT ON partidas
FOR EACH ROW
EXECUTE FUNCTION fn_registrar_historico();




INSERT INTO jogadores
(nickname, email, senha, ativo, banido)
VALUES
('AuthenticGames', 'AuthenticGames@email.com', 'senha123', TRUE, FALSE),
('VenonExtreme', 'VenonExtreme@email.com', 'senha456', TRUE, FALSE),
('Forever', 'Forever@email.com', 'senha789', TRUE, FALSE);




INSERT INTO modalidades
(nome, categoria)
VALUES
('Overwatch', 'FPS'),
('Minecraft', 'BuildBattle'),
('Street Fighter 3', 'Arcade');




INSERT INTO torneios
(nome, data_inicio, data_fim)
VALUES
('Campeonato Overwatch', CURRENT_DATE, CURRENT_DATE + 10),
('Torneio BuildBattles', CURRENT_DATE, CURRENT_DATE + 15),
('Copa StreetFighter', CURRENT_DATE, CURRENT_DATE + 20);




INSERT INTO partidas
(jogador_id, modalidade_id, torneio_id,
 titulo, data_agendada, status)
VALUES
(1, 1, 1,
 'Jogador_N¹ vs Eduardo',
 CURRENT_TIMESTAMP + INTERVAL '2 days',
 'Agendada'),

(2, 2, 2,
 'Homer vs Bart',
 CURRENT_TIMESTAMP + INTERVAL '5 days',
 'Agendada'),

(3, 3, 3,
 'Pro vs But',
 CURRENT_TIMESTAMP + INTERVAL '8 days',
 'Agendada');




CREATE OR REPLACE FUNCTION fn_buscar_jogadores(termo TEXT)
RETURNS TABLE (
    id INT,
    nickname VARCHAR(50),
    email VARCHAR(100),
    ativo BOOLEAN,
    banido BOOLEAN
)
LANGUAGE plpgsql
AS $$
BEGIN

    RETURN QUERY
    SELECT
        j.id,
        j.nickname,
        j.email,
        j.ativo,
        j.banido
    FROM jogadores AS j
    WHERE
        j.nickname LIKE '%' || termo || '%'
        OR j.email LIKE '%' || termo || '%';

END;
$$;



CREATE OR REPLACE VIEW vw_painel_principal AS
SELECT
    j.nickname,
    p.titulo AS titulo_partida,
    m.nome AS modalidade,
    m.categoria,
    p.data_agendada,
    p.status
FROM partidas p

JOIN jogadores j
    ON p.jogador_id = j.id

JOIN modalidades m
    ON p.modalidade_id = m.id;




CREATE OR REPLACE VIEW vw_cronograma_partidas AS
SELECT
    p.id,
    p.titulo,
    j.nickname,
    m.nome AS modalidade,
    p.data_agendada,
    p.status,
    (p.data_agendada::DATE - CURRENT_DATE) AS dias_restantes

FROM partidas p

JOIN jogadores j
    ON p.jogador_id = j.id

JOIN modalidades m
    ON p.modalidade_id = m.id;





-- SELECT * FROM vw_painel_principal;


-- SELECT * FROM vw_cronograma_partidas
-- ORDER BY data_agendada ASC;


-- SELECT * FROM fn_buscar_jogadores('GamerX');


-- SELECT * FROM historico_partidas;




-- UPDATE jogadores
-- SET banido = TRUE
-- WHERE id = 1;

-- -- Isso vai gera um erro de proposito

-- -- INSERT INTO partidas
-- -- (jogador_id, modalidade_id, torneio_id,
-- -- titulo, data_agendada)
-- -- VALUES
-- -- (1, 1, 1, 'Partida de teste',
-- -- CURRENT_TIMESTAMP + INTERVAL '3 days');


