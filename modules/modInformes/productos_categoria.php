<?php 

$title = $objeto->controller->title;

$categorias = $objeto->controller->categorias;

$productos = $objeto->controller->productos;

?>

<h3><?php echo $title; ?></h3>

<br>

<h4>Productos más vendidos por categoría:</h4>

<form class="form-inline" role="form" method="post" action="index.php?seccion=Informes&amp;subseccion=productos_categoria">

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

	<div class="form-group">

		<label class="sr-only" for="categoria">Categoría</label>

		<select name="categoria" class="form-control">

			<option value="">Categoría</option>

			<?php 

			if (!empty($categorias)) {

				foreach ($categorias[0]['children'] as $item) { ?>

					<option value="<?php echo $item['data']; ?>" <?php if ($item['data'] == $_POST['categoria']) { echo 'selected'; } ?>><?php echo $item['text']; ?></option>

				<?php }

			}

			?>

		</select>

	</div>	

	<button type="submit" class="btn btn-success"><i class="fa fa-search" arian-hidden="true"></i> Filtrar</button>

</form>



<?php 

if (!empty($productos)) {
?>

<table class="table table-striped table-hover" id="table2">

    <thead>

        <tr>

            <th>Cod.</th>

            <th>Referencia</th>

            <th>Nombre</th>

            <th width="5%">Cantidad</th>

            <th width="10%">Subtotal</th>

        </tr>

    </thead>

    <tbody>

	<?php

	$total_importe = $total_cantidad = 0;

	foreach ($productos as $item) { 

		$total_importe += $item->total;

		$total_cantidad += $item->cantidad;


	?>

		<tr>

			<td><?php echo $item->id_producto; ?></td>

			<td><?php echo $item->referencia; ?></td>

			<td><?php echo $item->detalles; ?></td>

			<td class="text-right"><?php echo number_format($item->cantidad, 2, ',', '.'); ?></td>

			<td class="text-right"><?php echo number_format($item->total, 2, ',', '.'); ?> &euro;</td>

		</tr>

	<?php } ?>

	</tbody>

</table>

<table class="table table-striped table-hover">

	<tr>

		<td class="text-right" style="background-color:#ff0" colspan="3"><b>Total:</b></td>

		<td class="text-right" style="background-color:#ff0" width="5%"><b><?php echo number_format($total_cantidad, 2, ',', '.'); ?></b></td>

		<td class="text-right" style="background-color:#ff0" width="10%"><b><?php echo number_format($total_importe, 2, ',', '.'); ?> &euro;</b></td>

	</tr>

</table>

<?php } ?>