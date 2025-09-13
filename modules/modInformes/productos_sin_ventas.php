<?php 
$title = $objeto->controller->title;
$productos = $objeto->controller->productos;
?>
<h3><?php echo $title; ?></h3>
<br>
<h4>Productos sin ventas:</h4><p><?php echo count($productos); ?> resultados</p>

<form class="form-inline" role="form" method="post" action="index.php?seccion=Informes&amp;subseccion=productos_sin_ventas">

	<div class="form-group">

		<div class="input-group date" id="dt1">

			<input type="text" name="fecha_desde" class="form-control" placeholder="Fecha inicio" autocomplete="off" value="<?php if (!empty($_POST['fecha_desde'])) echo $_POST['fecha_desde']; ?>">

			<span class="input-group-addon">

				<i class="fa fa-calendar" arian-hide="true"></i>

			</span>

		</div>

	</div>

	<div class="form-group">

		<div class="input-group date" id="dt2">

			<input type="text" name="fecha_hasta" class="form-control" placeholder="Fecha fin" autocomplete="off" value="<?php if (!empty($_POST['fecha_hasta'])) echo $_POST['fecha_hasta']; ?>">

			<span class="input-group-addon">

				<i class="fa fa-calendar" arian-hide="true"></i>

			</span>

		</div>

	</div>

	<button type="submit" class="btn btn-success"><i class="fa fa-search" arian-hidden="true"></i> Filtrar</button>

</form>


<?php 
if (!empty($productos)) {
?>
<table class="table table-striped table-hover" id="table">
    <thead>
        <tr>
            <th>Cod.</th>
            <th>Referencia</th>
            <th>Nombre</th>
        </tr>
    </thead>
    <tbody>
	<?php

	foreach ($productos as $item) { 
	?>
		<tr>
			<td><?php echo $item->id_producto; ?></td>
			<td><?php echo $item->referencia; ?></td>
			<td><a href="/azuanet/index.php?seccion=Catalogo&subseccion=productos&tab=ficha&id=<?php echo $item->id_producto; ?>"><?php echo $item->short_desc; ?></a></td>

		</tr>
	<?php } ?>		
	</tbody>
</table>
<?php } ?>