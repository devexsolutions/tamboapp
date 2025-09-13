<?php 
$title = $objeto->controller->title;
$clientes = $objeto->controller->clientes;
?>
<h3><?php echo $title; ?></h3>
<br>
<h4>Clientes con más pedidos:</h4>

<?php 
if (!empty($clientes)) {
?>
<table class="table table-striped table-hover" id="table_mas_pedidos">
    <thead>
        <tr>
            <th>#</th>
            <th>Nombre</th>
            <th>Nº Ventas</th>
            <th>Importe Total</th>
            <th>Email</th>
            <th>Telefono</th>
            <th>Activo</th>
            <th>Acciones</th>
        </tr>
    </thead>
    <tbody>
	<?php

	foreach ($clientes as $item) { 
	?>
		<tr>
			<td><?php echo $item->id_cliente; ?></td>
			<td><?php echo $item->nombre; ?></td>
			<td><?php echo $item->num_ventas; ?></td>
			<td><?php echo number_format($item->importe_total, 2, ',','.'); ?>€</td>
			<td><?php echo $item->email; ?></td>
			<td><?php echo $item->telefono; ?></td>
			<td>
            <?php if($item->activo == 1){ ?>
				<div class="alert alert-success center-block">Sí</div>
				<?php }else{ ?>
				<div class="alert alert-danger center-block">No</div>
				<?php }?>
            </td>
            <td>
                <a href="index.php?seccion=Clientes&subseccion=form&id=<?=$item->id_cliente?>" title="Editar" target="_blank"><i class="fa fa-edit fa-2x"></i></a>
            </td>
		</tr>
	<?php } ?>		
	</tbody>
</table>
<?php } ?>