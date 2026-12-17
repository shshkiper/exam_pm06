
SET NAMES utf8mb4;

CREATE TABLE IF NOT EXISTS users (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    login VARCHAR(50) NOT NULL UNIQUE,
    password_hash VARCHAR(64) NOT NULL DEFAULT '',
    role VARCHAR(50) NOT NULL DEFAULT 'Пользователь',
    failed_attempts INT NOT NULL DEFAULT 0,
    is_blocked TINYINT(1) NOT NULL DEFAULT 0
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS notes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    title VARCHAR(255) NOT NULL,
    content TEXT,
    id_user INT,
    created_at DATE,
    FOREIGN KEY (id_user) REFERENCES users(user_id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

INSERT INTO users (user_id, login, password_hash, role, failed_attempts, is_blocked) VALUES
(1, 'user25', '', 'Пользователь', 0, 0),
(2, 'admin_it', '', 'Пользователь', 0, 0),
(3, 'manager01', '', 'Пользователь', 0, 0),
(4, 'admin', SHA2('123456', 256), 'Администратор', 0, 0);

INSERT INTO notes (title, content, id_user, created_at) VALUES
('Конференция ИТ', 'Обсуждение новых технологий', 1, '2026-03-15'),
('Релиз проекта', 'Выкатка версии 1.0', 2, '2026-10-28'),
('Планёрка отдела', 'Распределение задач', 1, '2026-10-25'),
('Обновление сервера', 'Миграция на новую версию', 3, '2026-09-10'),
('Тестирование API', 'Проверка эндпоинтов', 2, '2026-10-20');