<?php
require_once 'config/database.php';

class EstadisticasController {
    private $db;

    public function __construct() {
        $this->db = getDB();
    }

    public function handleRequest($method, $path_parts) {
        // Validar autenticación
        $token = getAuthToken();
        if (!validateToken($token)) {
            errorResponse('Token inválido', 401);
        }

        switch ($method) {
            case 'GET':
                if (empty($path_parts[0])) {
                    $this->getEstadisticasGenerales();
                } elseif ($path_parts[0] === 'dashboard') {
                    $this->getDashboardStats();
                } elseif ($path_parts[0] === 'categorias') {
                    $this->getEstadisticasCategorias();
                } elseif ($path_parts[0] === 'ventas') {
                    $this->getEstadisticasVentas();
                }
                break;
            default:
                errorResponse('Método no permitido', 405);
        }
    }

    private function getEstadisticasGenerales() {
        try {
            $fecha_inicio = $_GET['fecha_inicio'] ?? date('Y-m-01'); // Primer día del mes actual
            $fecha_fin = $_GET['fecha_fin'] ?? date('Y-m-d'); // Hoy

            // Estadísticas básicas
            $stats = [];

            // Total de pedidos
            $sql = "SELECT COUNT(*) as total FROM azu_pedidos WHERE DATE(fecha_pedido) BETWEEN ? AND ?";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$fecha_inicio, $fecha_fin]);
            $stats['total_pedidos'] = (int)$stmt->fetch()['total'];

            // Pedidos por estado
            $sql = "
                SELECT estado, COUNT(*) as cantidad 
                FROM azu_pedidos 
                WHERE DATE(fecha_pedido) BETWEEN ? AND ?
                GROUP BY estado
            ";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$fecha_inicio, $fecha_fin]);
            $stats['pedidos_por_estado'] = $stmt->fetchAll();

            // Ingresos totales
            $sql = "SELECT SUM(total) as ingresos FROM azu_pedidos WHERE DATE(fecha_pedido) BETWEEN ? AND ? AND estado != 'cancelado'";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$fecha_inicio, $fecha_fin]);
            $stats['ingresos_totales'] = (float)($stmt->fetch()['ingresos'] ?? 0);

            // Pedidos por día
            $sql = "
                SELECT 
                    DATE(fecha_pedido) as fecha,
                    COUNT(*) as pedidos,
                    SUM(total) as ingresos
                FROM azu_pedidos 
                WHERE DATE(fecha_pedido) BETWEEN ? AND ?
                GROUP BY DATE(fecha_pedido)
                ORDER BY fecha ASC
            ";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$fecha_inicio, $fecha_fin]);
            $stats['pedidos_por_dia'] = $stmt->fetchAll();

            // Clientes activos
            $sql = "
                SELECT COUNT(DISTINCT id_cliente) as clientes_activos 
                FROM azu_pedidos 
                WHERE DATE(fecha_pedido) BETWEEN ? AND ?
            ";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$fecha_inicio, $fecha_fin]);
            $stats['clientes_activos'] = (int)$stmt->fetch()['clientes_activos'];

            jsonResponse($stats);

        } catch (Exception $e) {
            errorResponse('Error al obtener estadísticas: ' . $e->getMessage(), 500);
        }
    }

    private function getDashboardStats() {
        try {
            $stats = [];

            // Estadísticas de hoy
            $hoy = date('Y-m-d');
            
            $sql = "SELECT COUNT(*) as total FROM azu_pedidos WHERE DATE(fecha_pedido) = ?";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$hoy]);
            $stats['pedidos_hoy'] = (int)$stmt->fetch()['total'];

            $sql = "SELECT SUM(total) as ingresos FROM azu_pedidos WHERE DATE(fecha_pedido) = ? AND estado != 'cancelado'";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$hoy]);
            $stats['ingresos_hoy'] = (float)($stmt->fetch()['ingresos'] ?? 0);

            // Pedidos pendientes
            $sql = "SELECT COUNT(*) as total FROM azu_pedidos WHERE estado IN ('preparando', 'listo_recogida', 'en_reparto')";
            $stmt = $this->db->prepare($sql);
            $stmt->execute();
            $stats['pedidos_pendientes'] = (int)$stmt->fetch()['total'];

            // Estadísticas del mes
            $primer_dia_mes = date('Y-m-01');
            
            $sql = "SELECT COUNT(*) as total FROM azu_pedidos WHERE DATE(fecha_pedido) BETWEEN ? AND ?";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$primer_dia_mes, $hoy]);
            $stats['pedidos_mes'] = (int)$stmt->fetch()['total'];

            $sql = "SELECT SUM(total) as ingresos FROM azu_pedidos WHERE DATE(fecha_pedido) BETWEEN ? AND ? AND estado != 'cancelado'";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$primer_dia_mes, $hoy]);
            $stats['ingresos_mes'] = (float)($stmt->fetch()['ingresos'] ?? 0);

            // Productos más vendidos (últimos 30 días)
            $hace_30_dias = date('Y-m-d', strtotime('-30 days'));
            $sql = "
                SELECT 
                    pr.nombre,
                    pr.categoria,
                    SUM(pp.cantidad) as total_vendido,
                    SUM(pp.cantidad * pp.precio_unitario) as ingresos
                FROM azu_pedido_productos pp
                JOIN azu_productos pr ON pp.id_producto = pr.id_producto
                JOIN azu_pedidos p ON pp.id_pedido = p.id_pedido
                WHERE DATE(p.fecha_pedido) BETWEEN ? AND ? AND p.estado != 'cancelado'
                GROUP BY pp.id_producto
                ORDER BY total_vendido DESC
                LIMIT 10
            ";
            $stmt = $this->db->prepare($sql);
            $stmt->execute([$hace_30_dias, $hoy]);
            $stats['productos_mas_vendidos'] = $stmt->fetchAll();

            // Últimos pedidos
            $sql = "
                SELECT 
                    p.id_pedido,
                    p.fecha_pedido,
                    p.estado,
                    p.total,
                    CONCAT(c.nombre, ' ', c.apellidos) as cliente
                FROM azu_pedidos p
                JOIN azu_clientes c ON p.id_cliente = c.id_cliente
                ORDER BY p.fecha_pedido DESC
                LIMIT 10
            ";
            $stmt = $this->db->prepare($sql);
            $stmt->execute();
            $stats['ultimos_pedidos'] = $stmt->fetchAll();

            jsonResponse($stats);

        } catch (Exception $e) {
            errorResponse('Error al obtener estadísticas del dashboard: ' . $e->getMessage(), 500);
        }
    }

    private function getEstadisticasCategorias() {
        try {
            $fecha_inicio = $_GET['fecha_inicio'] ?? date('Y-m-01');
            $fecha_fin = $_GET['fecha_fin'] ?? date('Y-m-d');

            $sql = "
                SELECT 
                    pr.categoria,
                    COUNT(DISTINCT pp.id_producto) as productos_diferentes,
                    SUM(pp.cantidad) as total_vendido,
                    SUM(pp.cantidad * pp.precio_unitario) as ingresos,
                    AVG(pp.precio_unitario) as precio_promedio
                FROM azu_pedido_productos pp
                JOIN azu_productos pr ON pp.id_producto = pr.id_producto
                JOIN azu_pedidos p ON pp.id_pedido = p.id_pedido
                WHERE DATE(p.fecha_pedido) BETWEEN ? AND ? AND p.estado != 'cancelado'
                GROUP BY pr.categoria
                ORDER BY ingresos DESC
            ";

            $stmt = $this->db->prepare($sql);
            $stmt->execute([$fecha_inicio, $fecha_fin]);
            $categorias = $stmt->fetchAll();

            jsonResponse(['categorias' => $categorias]);

        } catch (Exception $e) {
            errorResponse('Error al obtener estadísticas de categorías: ' . $e->getMessage(), 500);
        }
    }

    private function getEstadisticasVentas() {
        try {
            $periodo = $_GET['periodo'] ?? 'mes'; // dia, semana, mes, año
            $fecha_inicio = $_GET['fecha_inicio'] ?? null;
            $fecha_fin = $_GET['fecha_fin'] ?? null;

            // Determinar fechas según el período
            switch ($periodo) {
                case 'dia':
                    $fecha_inicio = $fecha_inicio ?? date('Y-m-d');
                    $fecha_fin = $fecha_fin ?? date('Y-m-d');
                    $group_by = "DATE(fecha_pedido)";
                    break;
                case 'semana':
                    $fecha_inicio = $fecha_inicio ?? date('Y-m-d', strtotime('-7 days'));
                    $fecha_fin = $fecha_fin ?? date('Y-m-d');
                    $group_by = "DATE(fecha_pedido)";
                    break;
                case 'mes':
                    $fecha_inicio = $fecha_inicio ?? date('Y-m-01');
                    $fecha_fin = $fecha_fin ?? date('Y-m-d');
                    $group_by = "DATE(fecha_pedido)";
                    break;
                case 'año':
                    $fecha_inicio = $fecha_inicio ?? date('Y-01-01');
                    $fecha_fin = $fecha_fin ?? date('Y-m-d');
                    $group_by = "DATE_FORMAT(fecha_pedido, '%Y-%m')";
                    break;
                default:
                    $fecha_inicio = date('Y-m-01');
                    $fecha_fin = date('Y-m-d');
                    $group_by = "DATE(fecha_pedido)";
            }

            $sql = "
                SELECT 
                    $group_by as periodo,
                    COUNT(*) as total_pedidos,
                    SUM(CASE WHEN estado != 'cancelado' THEN total ELSE 0 END) as ingresos,
                    COUNT(CASE WHEN estado = 'entregado' THEN 1 END) as pedidos_entregados,
                    COUNT(CASE WHEN estado = 'cancelado' THEN 1 END) as pedidos_cancelados,
                    AVG(CASE WHEN estado != 'cancelado' THEN total END) as ticket_promedio
                FROM azu_pedidos 
                WHERE DATE(fecha_pedido) BETWEEN ? AND ?
                GROUP BY $group_by
                ORDER BY periodo ASC
            ";

            $stmt = $this->db->prepare($sql);
            $stmt->execute([$fecha_inicio, $fecha_fin]);
            $ventas = $stmt->fetchAll();

            jsonResponse([
                'periodo' => $periodo,
                'fecha_inicio' => $fecha_inicio,
                'fecha_fin' => $fecha_fin,
                'ventas' => $ventas
            ]);

        } catch (Exception $e) {
            errorResponse('Error al obtener estadísticas de ventas: ' . $e->getMessage(), 500);
        }
    }
}
?>