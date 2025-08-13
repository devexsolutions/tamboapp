-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Servidor: localhost:3306
-- Tiempo de generación: 07-08-2025 a las 09:54:51
-- Versión del servidor: 10.3.39-MariaDB
-- Versión de PHP: 8.4.8

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Base de datos: `supertambo`
--

-- --------------------------------------------------------

--
-- Estructura de tabla para la tabla `azu_pedidos`
--

CREATE TABLE `azu_pedidos` (
  `id_pedido` int(11) NOT NULL,
  `id_cesta` int(11) NOT NULL,
  `id_redsys` int(11) NOT NULL,
  `id_cliente` int(11) NOT NULL,
  `id_direccion` int(11) NOT NULL,
  `id_estado` int(11) NOT NULL,
  `tipo` enum('recogida','envio') NOT NULL DEFAULT 'envio',
  `metodo_pago` varchar(45) DEFAULT NULL,
  `subtotal` float DEFAULT NULL,
  `iva` float DEFAULT NULL,
  `portes` float NOT NULL,
  `total` float DEFAULT NULL,
  `fecha_pedido` datetime DEFAULT NULL,
  `fecha_entrega` date DEFAULT NULL,
  `franja_entrega` int(11) NOT NULL,
  `direccion` text NOT NULL,
  `observaciones` text NOT NULL,
  `pagado` tinyint(1) NOT NULL,
  `ip` varchar(15) NOT NULL,
  `observaciones_bultos` text NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=latin1 COLLATE=latin1_spanish_ci;

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `azu_pedidos`
--
ALTER TABLE `azu_pedidos`
  ADD PRIMARY KEY (`id_pedido`,`id_cliente`,`id_estado`),
  ADD KEY `fk_azu_pedidos_azu_clientes1_idx` (`id_cliente`),
  ADD KEY `fk_azu_pedidos_azu_estados1_idx` (`id_estado`),
  ADD KEY `fecha_pedido` (`fecha_pedido`),
  ADD KEY `fecha_entrega` (`fecha_entrega`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `azu_pedidos`
--
ALTER TABLE `azu_pedidos`
  MODIFY `id_pedido` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=8270;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
