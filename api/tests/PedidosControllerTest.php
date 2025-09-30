<?php
require_once __DIR__ . '/../vendor/autoload.php';
require_once __DIR__ . '/../controllers/PedidosController.php';

use PHPUnit\Framework\TestCase;
use PHPUnit\Framework\MockObject\MockObject;

class PedidosControllerTest extends TestCase
{
    private $controller;
    private $mockPdo;
    private $mockDevolucionService;

    protected function setUp(): void
    {
        // Mock PDO
        $this->mockPdo = $this->createMock(PDO::class);
        
        // Mock DevolucionService
        $this->mockDevolucionService = $this->createMock(DevolucionService::class);
        
        // Crear controller con dependencias mockeadas
        $this->controller = new PedidosController();
        
        // Inyectar mocks usando reflection si es necesario
        $reflection = new ReflectionClass($this->controller);
        if ($reflection->hasProperty('pdo')) {
            $pdoProperty = $reflection->getProperty('pdo');
            $pdoProperty->setAccessible(true);
            $pdoProperty->setValue($this->controller, $this->mockPdo);
        }
    }

    public function testProcesarDevolucion()
    {
        // Configurar mock para DevolucionService
        $this->mockDevolucionService
            ->expects($this->once())
            ->method('procesarDevolucion')
            ->with(123, [['producto_id' => 1, 'cantidad' => 2]], 'Producto defectuoso')
            ->willReturn(['success' => true, 'devolucion_id' => 456]);

        // Simular request
        $_SERVER['REQUEST_METHOD'] = 'POST';
        $_SERVER['REQUEST_URI'] = '/api/pedidos/123/devoluciones';
        
        // Mock input data
        $inputData = json_encode([
            'productos' => [['producto_id' => 1, 'cantidad' => 2]],
            'motivo' => 'Producto defectuoso'
        ]);
        
        // Capturar output
        ob_start();
        
        // Simular php://input
        $tempFile = tmpfile();
        fwrite($tempFile, $inputData);
        rewind($tempFile);
        
        // Ejecutar método (necesitarás adaptar esto según tu implementación)
        $result = $this->controller->handleRequest();
        
        $output = ob_get_clean();
        fclose($tempFile);
        
        // Verificar resultado
        $this->assertNotEmpty($output);
        $response = json_decode($output, true);
        $this->assertTrue($response['success'] ?? false);
    }

    public function testConsultarDevolucion()
    {
        // Configurar mock
        $expectedData = [
            'id' => 456,
            'pedido_id' => 123,
            'estado' => 'pendiente',
            'productos' => [['producto_id' => 1, 'cantidad' => 2]]
        ];
        
        $this->mockDevolucionService
            ->expects($this->once())
            ->method('consultarDevolucion')
            ->with(456)
            ->willReturn($expectedData);

        $_SERVER['REQUEST_METHOD'] = 'GET';
        $_SERVER['REQUEST_URI'] = '/api/devoluciones/456';
        
        ob_start();
        $this->controller->handleRequest();
        $output = ob_get_clean();
        
        $response = json_decode($output, true);
        $this->assertEquals($expectedData, $response);
    }

    public function testObtenerHistorialDevoluciones()
    {
        $expectedHistorial = [
            ['id' => 456, 'pedido_id' => 123, 'fecha' => '2024-01-15'],
            ['id' => 457, 'pedido_id' => 124, 'fecha' => '2024-01-16']
        ];
        
        $this->mockDevolucionService
            ->expects($this->once())
            ->method('obtenerHistorialDevoluciones')
            ->with(123)
            ->willReturn($expectedHistorial);

        $_SERVER['REQUEST_METHOD'] = 'GET';
        $_SERVER['REQUEST_URI'] = '/api/pedidos/123/devoluciones';
        
        ob_start();
        $this->controller->handleRequest();
        $output = ob_get_clean();
        
        $response = json_decode($output, true);
        $this->assertEquals($expectedHistorial, $response);
    }

    public function testActualizarEstadoDevolucion()
    {
        $this->mockDevolucionService
            ->expects($this->once())
            ->method('actualizarEstadoDevolucion')
            ->with(456, 'aprobada')
            ->willReturn(true);

        $_SERVER['REQUEST_METHOD'] = 'PUT';
        $_SERVER['REQUEST_URI'] = '/api/devoluciones/456/estado';
        
        $inputData = json_encode(['estado' => 'aprobada']);
        $tempFile = tmpfile();
        fwrite($tempFile, $inputData);
        rewind($tempFile);
        
        ob_start();
        $this->controller->handleRequest();
        $output = ob_get_clean();
        fclose($tempFile);
        
        $response = json_decode($output, true);
        $this->assertTrue($response['success'] ?? false);
    }

    protected function tearDown(): void
    {
        unset($_SERVER['REQUEST_METHOD']);
        unset($_SERVER['REQUEST_URI']);
        $this->controller = null;
        $this->mockPdo = null;
        $this->mockDevolucionService = null;
    }
}