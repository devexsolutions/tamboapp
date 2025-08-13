-- Esquema de base de datos para el sistema de chat

-- Tabla de chats
CREATE TABLE IF NOT EXISTS chats (
    id INT AUTO_INCREMENT PRIMARY KEY,
    usuario_id INT NOT NULL,
    cliente_id INT NOT NULL,
    titulo VARCHAR(255) NOT NULL,
    fecha_creacion DATETIME NOT NULL,
    fecha_ultimo_mensaje DATETIME NULL,
    activo BOOLEAN DEFAULT TRUE,
    INDEX idx_usuario_id (usuario_id),
    INDEX idx_cliente_id (cliente_id),
    INDEX idx_fecha_ultimo_mensaje (fecha_ultimo_mensaje)
);

-- Tabla de mensajes
CREATE TABLE IF NOT EXISTS mensajes (
    id INT AUTO_INCREMENT PRIMARY KEY,
    chat_id INT NOT NULL,
    usuario_id INT NULL, -- NULL si el mensaje es del cliente
    cliente_id INT NULL, -- NULL si el mensaje es del usuario
    contenido TEXT NOT NULL,
    tipo ENUM('texto', 'imagen', 'archivo', 'ubicacion') DEFAULT 'texto',
    fecha_envio DATETIME NOT NULL,
    leido BOOLEAN DEFAULT FALSE,
    archivo_url VARCHAR(500) NULL,
    FOREIGN KEY (chat_id) REFERENCES chats(id) ON DELETE CASCADE,
    INDEX idx_chat_id (chat_id),
    INDEX idx_fecha_envio (fecha_envio),
    INDEX idx_leido (leido)
);

-- Insertar datos de ejemplo
INSERT INTO chats (usuario_id, cliente_id, titulo, fecha_creacion, activo) VALUES
(1, 1, 'Chat con Cliente Premium', '2024-01-15 10:00:00', TRUE),
(1, 2, 'Consulta sobre pedido', '2024-01-16 14:30:00', TRUE);

INSERT INTO mensajes (chat_id, usuario_id, cliente_id, contenido, tipo, fecha_envio, leido) VALUES
(1, 1, NULL, 'Hola, ¿en qué puedo ayudarte?', 'texto', '2024-01-15 10:01:00', TRUE),
(1, NULL, 1, 'Tengo una consulta sobre mi pedido', 'texto', '2024-01-15 10:02:00', TRUE),
(1, 1, NULL, 'Por supuesto, dime el número de pedido', 'texto', '2024-01-15 10:03:00', TRUE),
(2, NULL, 2, '¿A qué hora llega mi pedido?', 'texto', '2024-01-16 14:31:00', FALSE),
(2, 1, NULL, 'Tu pedido llegará entre las 16:00 y 18:00', 'texto', '2024-01-16 14:35:00', TRUE);