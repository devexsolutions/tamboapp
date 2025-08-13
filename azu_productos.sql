-- phpMyAdmin SQL Dump
-- version 5.2.2
-- https://www.phpmyadmin.net/
--
-- Servidor: localhost:3306
-- Tiempo de generación: 07-08-2025 a las 10:04:03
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
-- Estructura de tabla para la tabla `azu_productos`
--

CREATE TABLE `azu_productos` (
  `id_producto` int(11) NOT NULL,
  `id_cat_web` int(11) DEFAULT NULL,
  `id_tambo` int(11) NOT NULL,
  `referencia` varchar(30) DEFAULT NULL,
  `short_desc` varchar(45) DEFAULT NULL,
  `long_desc` varchar(150) DEFAULT NULL,
  `texto_web` varchar(255) NOT NULL,
  `precio` decimal(10,2) DEFAULT NULL,
  `precio_oferta` decimal(5,2) DEFAULT NULL,
  `iva` int(11) DEFAULT NULL,
  `oferta` varchar(1) DEFAULT NULL,
  `stock` int(11) DEFAULT NULL,
  `control_stock` tinyint(1) NOT NULL,
  `unidad_etiquetas` varchar(45) DEFAULT NULL,
  `texto_etiquetas` varchar(150) DEFAULT NULL,
  `meta_titulo` varchar(60) DEFAULT NULL,
  `meta_desc` varchar(160) DEFAULT NULL,
  `meta_keys` varchar(250) DEFAULT NULL,
  `url` varchar(100) DEFAULT NULL,
  `date_added` date NOT NULL,
  `activo` int(11) NOT NULL,
  `orden` int(11) NOT NULL,
  `destacado` tinyint(1) NOT NULL,
  `fecha_baja` datetime DEFAULT NULL,
  `max_uds_pedido` tinyint(3) UNSIGNED NOT NULL,
  `prioridad` tinyint(1) NOT NULL DEFAULT 9,
  `control_multiplo` int(1) UNSIGNED NOT NULL
) ENGINE=MyISAM DEFAULT CHARSET=latin1 COLLATE=latin1_spanish_ci;

--
-- Índices para tablas volcadas
--

--
-- Indices de la tabla `azu_productos`
--
ALTER TABLE `azu_productos`
  ADD PRIMARY KEY (`id_producto`),
  ADD KEY `referencia` (`referencia`),
  ADD KEY `id_categoria` (`id_cat_web`),
  ADD KEY `id_tambo` (`id_tambo`),
  ADD KEY `url` (`url`),
  ADD KEY `prioridad` (`prioridad`);
ALTER TABLE `azu_productos` ADD FULLTEXT KEY `texto_web` (`texto_web`);

--
-- AUTO_INCREMENT de las tablas volcadas
--

--
-- AUTO_INCREMENT de la tabla `azu_productos`
--
ALTER TABLE `azu_productos`
  MODIFY `id_producto` int(11) NOT NULL AUTO_INCREMENT;
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
