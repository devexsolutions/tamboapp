<?php 
$title = $objeto->controller->title;
$productos = $objeto->controller->productos;
?>
<h3><?php echo $title; ?></h3>
<br>
<h4>Productos sin Precios:</h4><p><?php echo count($productos); ?> resultados</p>

<form class="form-inline" role="form" method="post" action="index.php?seccion=Informes&subseccion=productos_sin_precios">

  <div class="form-group">
    <label for="activo">Activo:</label>
    <select name="activo" id="activo" class="form-control">
      <option value="">-- Todos --</option>
      <option value="1">Sí</option>
      <option value="0">No</option>
    </select>
  </div>

  <button type="submit" class="btn btn-success">
    <i class="fa fa-search" aria-hidden="true"></i> Filtrar
  </button>

</form>



<?php 
if (!empty($productos)) {
?>
<table class="table table-striped table-hover" id="tableSinPrecios">
    <thead>
        <tr>
            <th>Cod.</th>
            <th>Referencia</th>
            <th>Id Tambo</th>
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
			<td><?php echo $item->id_tambo; ?></td>
			<td><a href="/azuanet/index.php?seccion=Catalogo&subseccion=productos&tab=ficha&id=<?php echo $item->id_producto; ?>"><?php echo $item->short_desc; ?></a></td>

		</tr>
	<?php } ?>		
	</tbody>
</table>
<?php } ?>