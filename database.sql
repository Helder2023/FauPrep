-- ======================================================
-- NOME DO BANCO: fauprep_db
-- DESCRIÇÃO: Banco de dados completo para a plataforma FAU PREP
-- VERSÃO: 2.0
-- ======================================================

CREATE DATABASE IF NOT EXISTS fauPrep;
USE fauPrep;


-- ======================================================
-- 1. MÓDULO DE AUTENTICAÇÃO (BASE COMUM)
-- ======================================================

-- Tabela de tipos de utilizador (roles)
CREATE TABLE IF NOT EXISTS roles (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(50) NOT NULL UNIQUE,
    descricao TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- Inserir roles padrão
INSERT INTO roles (nome, descricao) VALUES 
('admin', 'Administrador do sistema'),
('estudante', 'Estudante da plataforma');

-- Tabela de utilizadores (base comum - apenas autenticação)
CREATE TABLE IF NOT EXISTS usuarios (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    role_id INT NOT NULL DEFAULT 2,
    status ENUM('ativo', 'inativo', 'pendente') DEFAULT 'pendente',
    ultimo_acesso DATETIME,
    ultimo_ip VARCHAR(45),
    remember_token VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (role_id) REFERENCES roles(id) ON DELETE RESTRICT
);

-- ======================================================
-- 2. TABELA DE ADMINISTRADORES (SEPARADA)
-- ======================================================

-- Tabela de administradores - SEM relação com usuarios
-- Os admins são cadastrados separadamente, sem depender da tabela usuarios
CREATE TABLE IF NOT EXISTS administradores (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    telefone VARCHAR(20),
    nivel ENUM('super_admin', 'admin') DEFAULT 'admin',
    status ENUM('ativo', 'inativo') DEFAULT 'ativo',
    ultimo_login DATETIME,
    ultimo_ip VARCHAR(45),
    remember_token VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Inserir administrador padrão (senha: admin123)
-- Para gerar hash BCRYPT use: password_hash('admin123', PASSWORD_BCRYPT)
INSERT INTO administradores (nome, email, senha, nivel, status) VALUES 
('Administrador', 'admin@fauprep.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', 'super_admin', 'ativo');

-- ======================================================
-- 3. TABELA DE ESTUDANTES (SEPARADA)
-- ======================================================

-- Tabela de estudantes - SEM relação com usuarios
-- Os estudantes são cadastrados separadamente
CREATE TABLE IF NOT EXISTS estudantes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    senha VARCHAR(255) NOT NULL,
    telefone VARCHAR(20),
    data_nascimento DATE,
    genero ENUM('masculino', 'feminino', 'outro'),
    curso_interesse VARCHAR(100),
    instituicao_origem VARCHAR(200),
    cidade VARCHAR(100),
    bi VARCHAR(50),
    status ENUM('ativo', 'inativo', 'pendente') DEFAULT 'pendente',
    plano_id INT,
    ultimo_acesso DATETIME,
    ultimo_ip VARCHAR(45),
    remember_token VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- ======================================================
-- 4. TABELA DE SESSÕES (OPCIONAL - PARA AMBOS)
-- ======================================================

-- Tabela de sessões (para rastrear logins de estudantes e admins)
CREATE TABLE IF NOT EXISTS sessoes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    usuario_tipo ENUM('admin', 'estudante') NOT NULL,
    usuario_id INT NOT NULL,
    token VARCHAR(255) NOT NULL,
    ip VARCHAR(45),
    user_agent TEXT,
    data_login DATETIME DEFAULT CURRENT_TIMESTAMP,
    data_logout DATETIME,
    status ENUM('ativa', 'encerrada') DEFAULT 'ativa'
);

-- ======================================================
-- 5. MÓDULO DE INSTITUIÇÕES, CURSOS E DISCIPLINAS
-- ======================================================

-- Tabela de universidades/instituições
CREATE TABLE IF NOT EXISTS universidades (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(200) NOT NULL,
    sigla VARCHAR(20),
    cidade VARCHAR(100),
    endereco TEXT,
    telefone VARCHAR(20),
    email VARCHAR(100),
    website VARCHAR(200),
    logo VARCHAR(255),
    ativo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Tabela de cursos
CREATE TABLE IF NOT EXISTS cursos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    universidade_id INT NOT NULL,
    nome VARCHAR(200) NOT NULL,
    duracao_anos INT,
    grau ENUM('licenciatura', 'mestrado', 'doutorado', 'tecnico') DEFAULT 'licenciatura',
    descricao TEXT,
    ativo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (universidade_id) REFERENCES universidades(id) ON DELETE CASCADE
);

-- Tabela de disciplinas
CREATE TABLE IF NOT EXISTS disciplinas (
    id INT PRIMARY KEY AUTO_INCREMENT,
    curso_id INT NOT NULL,
    nome VARCHAR(100) NOT NULL,
    codigo VARCHAR(20),
    carga_horaria VARCHAR(20),
    semestre INT,
    descricao TEXT,
    ativo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (curso_id) REFERENCES cursos(id) ON DELETE CASCADE
);

-- ======================================================
-- 6. MÓDULO DE PLANOS E ASSINATURAS
-- ======================================================

-- Tabela de planos
CREATE TABLE IF NOT EXISTS planos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    slug VARCHAR(50) UNIQUE,
    preco DECIMAL(10,2) NOT NULL DEFAULT 0,
    duracao_meses INT NOT NULL DEFAULT 1,
    descricao TEXT,
    features JSON,
    popular BOOLEAN DEFAULT FALSE,
    ativo BOOLEAN DEFAULT TRUE,
    ordem INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Inserir planos padrão
INSERT INTO planos (nome, slug, preco, duracao_meses, descricao, features, popular, ordem) VALUES 
('Grátis', 'gratis', 0, 0, 'Acesso básico para começar', '["3 provas demonstrativas", "2 resumos gratuitos", "1 simulado básico"]', FALSE, 1),
('Premium Semestral', 'premium', 5000, 6, 'Acesso completo por 6 meses', '["Todas as provas", "Todos os resumos", "20+ simulados", "Correção automática", "Estatísticas avançadas", "Download de PDFs", "Suporte prioritário"]', TRUE, 2);

-- Tabela de assinaturas (relacionada a estudantes)
CREATE TABLE IF NOT EXISTS assinaturas (
    id INT PRIMARY KEY AUTO_INCREMENT,
    estudante_id INT NOT NULL,
    plano_id INT NOT NULL,
    data_inicio DATE NOT NULL,
    data_expiracao DATE,
    status ENUM('ativa', 'expirada', 'cancelada', 'pendente') DEFAULT 'pendente',
    valor_pago DECIMAL(10,2),
    metodo_pagamento ENUM('multicaixa', 'transferencia', 'deposito', 'manual'),
    referencia VARCHAR(100),
    cancelado_em DATETIME,
    motivo_cancelamento TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (estudante_id) REFERENCES estudantes(id) ON DELETE CASCADE,
    FOREIGN KEY (plano_id) REFERENCES planos(id) ON DELETE RESTRICT
);

-- Tabela de histórico de assinaturas
CREATE TABLE IF NOT EXISTS historico_assinaturas (
    id INT PRIMARY KEY AUTO_INCREMENT,
    assinatura_id INT,
    estudante_id INT NOT NULL,
    evento ENUM('nova', 'renovacao', 'cancelamento', 'upgrade', 'downgrade') NOT NULL,
    plano_anterior_id INT,
    plano_novo_id INT,
    valor DECIMAL(10,2),
    detalhes TEXT,
    data_evento DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (assinatura_id) REFERENCES assinaturas(id) ON DELETE SET NULL,
    FOREIGN KEY (estudante_id) REFERENCES estudantes(id) ON DELETE CASCADE,
    FOREIGN KEY (plano_anterior_id) REFERENCES planos(id) ON DELETE SET NULL,
    FOREIGN KEY (plano_novo_id) REFERENCES planos(id) ON DELETE SET NULL
);

-- ======================================================
-- 7. MÓDULO DE PAGAMENTOS E FINANÇAS
-- ======================================================

-- Tabela de transações (relacionada a estudantes)
CREATE TABLE IF NOT EXISTS transacoes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    estudante_id INT NOT NULL,
    assinatura_id INT,
    referencia VARCHAR(100) UNIQUE,
    valor DECIMAL(10,2) NOT NULL,
    tipo ENUM('assinatura', 'renovacao', 'upgrade') DEFAULT 'assinatura',
    metodo ENUM('multicaixa', 'transferencia', 'deposito', 'manual') NOT NULL,
    status ENUM('pago', 'pendente', 'falha', 'estornado') DEFAULT 'pendente',
    comprovativo VARCHAR(255),
    observacao TEXT,
    data_pagamento DATETIME,
    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (estudante_id) REFERENCES estudantes(id) ON DELETE CASCADE,
    FOREIGN KEY (assinatura_id) REFERENCES assinaturas(id) ON DELETE SET NULL
);

-- Tabela de saídas/despesas (gestão financeira do admin)
CREATE TABLE IF NOT EXISTS saidas (
    id INT PRIMARY KEY AUTO_INCREMENT,
    descricao VARCHAR(200) NOT NULL,
    categoria ENUM('hospedagem', 'marketing', 'equipe', 'ferramentas', 'outros') NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    data DATE NOT NULL,
    comprovante VARCHAR(255),
    observacao TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- ======================================================
-- 8. MÓDULO DE CONTEÚDO (PROVAS, SIMULADOS, RESUMOS)
-- ======================================================

-- Tabela de provas
CREATE TABLE IF NOT EXISTS provas (
    id INT PRIMARY KEY AUTO_INCREMENT,
    titulo VARCHAR(200) NOT NULL,
    descricao TEXT,
    disciplina_id INT,
    ano YEAR NOT NULL,
    tipo ENUM('normal', 'recurso') DEFAULT 'normal',
    arquivo VARCHAR(255) NOT NULL,
    formato ENUM('pdf', 'imagem') DEFAULT 'pdf',
    tamanho_mb DECIMAL(5,2),
    downloads INT DEFAULT 0,
    tipo_acesso ENUM('gratis', 'premium') DEFAULT 'gratis',
    destaque BOOLEAN DEFAULT FALSE,
    ativo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (disciplina_id) REFERENCES disciplinas(id) ON DELETE SET NULL
);

-- Tabela de simulados
CREATE TABLE IF NOT EXISTS simulados (
    id INT PRIMARY KEY AUTO_INCREMENT,
    titulo VARCHAR(200) NOT NULL,
    descricao TEXT,
    disciplina_id INT,
    tipo ENUM('completo', 'disciplina', 'minis') DEFAULT 'completo',
    nivel ENUM('facil', 'medio', 'dificil') DEFAULT 'medio',
    total_questoes INT DEFAULT 0,
    duracao_minutos INT,
    tipo_acesso ENUM('gratis', 'premium') DEFAULT 'gratis',
    popularidade INT DEFAULT 0,
    destaque BOOLEAN DEFAULT FALSE,
    ativo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (disciplina_id) REFERENCES disciplinas(id) ON DELETE SET NULL
);

-- Tabela de questões dos simulados
CREATE TABLE IF NOT EXISTS questoes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    simulado_id INT NOT NULL,
    texto TEXT NOT NULL,
    opcoes JSON NOT NULL,
    correta INT NOT NULL,
    ordem INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (simulado_id) REFERENCES simulados(id) ON DELETE CASCADE
);

-- Tabela de resumos
CREATE TABLE IF NOT EXISTS resumos (
    id INT PRIMARY KEY AUTO_INCREMENT,
    titulo VARCHAR(200) NOT NULL,
    descricao TEXT,
    disciplina_id INT,
    paginas INT,
    nivel ENUM('iniciante', 'intermediario', 'avancado') DEFAULT 'intermediario',
    arquivo VARCHAR(255) NOT NULL,
    formato ENUM('pdf', 'imagem') DEFAULT 'pdf',
    tamanho_mb DECIMAL(5,2),
    downloads INT DEFAULT 0,
    tipo_acesso ENUM('gratis', 'premium') DEFAULT 'gratis',
    destaque BOOLEAN DEFAULT FALSE,
    ativo BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (disciplina_id) REFERENCES disciplinas(id) ON DELETE SET NULL
);

-- ======================================================
-- 9. MÓDULO DE PROGRESSO DO ESTUDANTE
-- ======================================================

-- Tabela de progresso do estudante (simulados realizados)
CREATE TABLE IF NOT EXISTS progresso_simulados (
    id INT PRIMARY KEY AUTO_INCREMENT,
    estudante_id INT NOT NULL,
    simulado_id INT NOT NULL,
    questoes_respondidas JSON,
    total_acertos INT DEFAULT 0,
    nota DECIMAL(5,2) DEFAULT 0,
    tempo_gasto INT,
    data_inicio DATETIME,
    data_conclusao DATETIME,
    status ENUM('iniciado', 'concluido', 'abandonado') DEFAULT 'iniciado',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (estudante_id) REFERENCES estudantes(id) ON DELETE CASCADE,
    FOREIGN KEY (simulado_id) REFERENCES simulados(id) ON DELETE CASCADE
);

-- Tabela de histórico de downloads
CREATE TABLE IF NOT EXISTS historico_downloads (
    id INT PRIMARY KEY AUTO_INCREMENT,
    estudante_id INT NOT NULL,
    tipo ENUM('prova', 'resumo') NOT NULL,
    item_id INT NOT NULL,
    data_download DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (estudante_id) REFERENCES estudantes(id) ON DELETE CASCADE
);

-- ======================================================
-- 10. MÓDULO DE NOTIFICAÇÕES
-- ======================================================

-- Tabela de notificações (para estudantes)
CREATE TABLE IF NOT EXISTS notificacoes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    estudante_id INT,
    titulo VARCHAR(200) NOT NULL,
    mensagem TEXT NOT NULL,
    tipo ENUM('info', 'success', 'warning', 'danger') DEFAULT 'info',
    lida BOOLEAN DEFAULT FALSE,
    data_envio DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (estudante_id) REFERENCES estudantes(id) ON DELETE CASCADE
);

-- Tabela de notificações para administradores
CREATE TABLE IF NOT EXISTS notificacoes_admin (
    id INT PRIMARY KEY AUTO_INCREMENT,
    admin_id INT,
    titulo VARCHAR(200) NOT NULL,
    mensagem TEXT NOT NULL,
    tipo ENUM('info', 'success', 'warning', 'danger') DEFAULT 'info',
    lida BOOLEAN DEFAULT FALSE,
    data_envio DATETIME DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES administradores(id) ON DELETE CASCADE
);

-- ======================================================
-- 11. MÓDULO DE SUPORTE (TICKETS)
-- ======================================================

-- Tabela de tickets de suporte (para estudantes)
CREATE TABLE IF NOT EXISTS tickets (
    id INT PRIMARY KEY AUTO_INCREMENT,
    estudante_id INT NOT NULL,
    assunto VARCHAR(200) NOT NULL,
    categoria ENUM('duvida', 'problema_tecnico', 'pagamento', 'sugestao', 'outro') DEFAULT 'duvida',
    status ENUM('aberto', 'em_andamento', 'resolvido', 'fechado') DEFAULT 'aberto',
    prioridade ENUM('baixa', 'media', 'alta') DEFAULT 'media',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (estudante_id) REFERENCES estudantes(id) ON DELETE CASCADE
);

-- Tabela de mensagens dos tickets
CREATE TABLE IF NOT EXISTS ticket_mensagens (
    id INT PRIMARY KEY AUTO_INCREMENT,
    ticket_id INT NOT NULL,
    remetente_tipo ENUM('estudante', 'admin') NOT NULL,
    remetente_id INT NOT NULL,
    mensagem TEXT NOT NULL,
    anexo VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (ticket_id) REFERENCES tickets(id) ON DELETE CASCADE
);

-- ======================================================
-- 12. MÓDULO DE LOGS
-- ======================================================

-- Tabela de logs de atividade (para estudantes)
CREATE TABLE IF NOT EXISTS logs_estudantes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    estudante_id INT,
    acao VARCHAR(100) NOT NULL,
    descricao TEXT,
    ip VARCHAR(45),
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (estudante_id) REFERENCES estudantes(id) ON DELETE SET NULL
);

-- Tabela de logs de atividade (para administradores)
CREATE TABLE IF NOT EXISTS logs_admins (
    id INT PRIMARY KEY AUTO_INCREMENT,
    admin_id INT,
    acao VARCHAR(100) NOT NULL,
    descricao TEXT,
    ip VARCHAR(45),
    user_agent TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES administradores(id) ON DELETE SET NULL
);

-- ======================================================
-- 13. MÓDULO DE CONFIGURAÇÕES
-- ======================================================

-- Tabela de configurações do sistema
CREATE TABLE IF NOT EXISTS configuracoes (
    id INT PRIMARY KEY AUTO_INCREMENT,
    chave VARCHAR(100) NOT NULL UNIQUE,
    valor TEXT,
    tipo ENUM('text', 'number', 'boolean', 'json', 'file') DEFAULT 'text',
    descricao TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);

-- Inserir configurações padrão
INSERT INTO configuracoes (chave, valor, tipo, descricao) VALUES 
('site_nome', 'FAU PREP', 'text', 'Nome da plataforma'),
('site_email', 'contato@fauprep.com', 'text', 'E-mail de contacto'),
('site_telefone', '+244 923 456 789', 'text', 'Telefone de contacto'),
('site_endereco', 'Luanda, Angola', 'text', 'Endereço da empresa'),
('notificacoes_email', 'true', 'boolean', 'Ativar notificações por e-mail'),
('notificacoes_push', 'false', 'boolean', 'Ativar notificações push'),
('tentativas_login', '5', 'number', 'Número máximo de tentativas de login'),
('bloqueio_minutos', '30', 'number', 'Minutos de bloqueio após tentativas falhas');

-- ======================================================
-- 16. DADOS DE EXEMPLO (OPCIONAL - PARA TESTES)
-- ======================================================

-- Inserir universidades de exemplo
INSERT INTO universidades (nome, sigla, cidade) VALUES 
('Universidade Agostinho Neto', 'UAN', 'Luanda'),
('Universidade Católica de Angola', 'UCAN', 'Luanda'),
('Universidade Jean Piaget de Angola', 'UniPiaget', 'Luanda');

-- Inserir cursos de exemplo
INSERT INTO cursos (universidade_id, nome, duracao_anos, grau) VALUES 
(1, 'Medicina', 6, 'licenciatura'),
(1, 'Engenharia Informática', 5, 'licenciatura'),
(1, 'Direito', 4, 'licenciatura'),
(2, 'Medicina', 6, 'licenciatura'),
(2, 'Psicologia', 4, 'licenciatura');

-- Inserir disciplinas de exemplo
INSERT INTO disciplinas (curso_id, nome, carga_horaria, semestre) VALUES 
(1, 'Anatomia Humana', '80h', 1),
(1, 'Fisiologia', '60h', 2),
(2, 'Programação Web', '60h', 3),
(2, 'Banco de Dados', '60h', 4),
(3, 'Direito Constitucional', '60h', 1);

-- Inserir estudante de exemplo (senha: 123456)
INSERT INTO estudantes (nome, email, senha, telefone, status, plano_id) VALUES 
('João Silva', 'joao@email.com', '$2y$10$92IXUNpkjO0rOQ5byMi.Ye4oKoEa3Ro9llC/.og/at2.uheWG/igi', '+244 923 456 789', 'ativo', 2);

-- ======================================================
-- FIM DO SCRIPT
-- ======================================================