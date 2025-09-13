<form class="form-inline" role="form" method="post" action="index.php?seccion=Clientes&subseccion=listado">
	<div class="form-group">
		<h3>Filtrar:</h3>
    </div>
  <div class="form-group">
    <input type="text" class="form-control" id="nombre" name="nombre" placeholder="Nombre" value="<?=$objeto->controller->filtros['nombre']?>">
  </div>
  
   <div class="form-group">
    <input type="text" class="form-control" id="email" name="email" placeholder="Email" value="<?=$objeto->controller->filtros['email']?>">
  </div>
  
  <div class="form-group">
  	 <label class="sr-only" for="num_results">Resultados por página</label>
   	<select name="num_results" class="form-control" >
    	<option <?php if($objeto->controller->filtros['num_results'] == 15){ ?> selected <?php }?>>15</option>
        <option <?php if($objeto->controller->filtros['num_results'] == 30){ ?> selected <?php }?>>30</option>
        <option <?php if($objeto->controller->filtros['num_results'] == 50){ ?> selected <?php }?>>50</option>
        <option <?php if($objeto->controller->filtros['num_results'] == 100){ ?> selected <?php }?>>100</option>
        <option <?php if($objeto->controller->filtros['num_results'] == 200){ ?> selected <?php }?>>200</option>
        <option <?php if($objeto->controller->filtros['num_results'] == 6000){ ?> selected <?php }?>>6000</option>
    </select>
  </div>
  <button type="submit" class="btn btn-default">Filtrar</button>
</form>

<table class="table table-hover table-bordered" id="tabla-extended">
	<thead>
		<tr>
			<th>#</th>
			<th>Nombre</th>
			<th>Email</th>
			<th>Teléfono</th>
			<th width="5%">Activo</th>
			<th>Acciones</th>
		</tr>
	</thead>
	<tbody>
		<? if($objeto->controller->listado){

	foreach ($objeto->controller->listado as $elemento){;?>

		<tr>
			<td><?=$elemento->id_cliente?></td>
			<td>
				<?=$elemento->nombre?>
				<?php if($elemento->incompleto === true){ ?>
				<span class="label label-warning">Temp*</span>
				<?php }?>
			</td>
			<td><?=$elemento->email?></td>
			<td><?=$elemento->telefono?></td>
			<td>
				<?php if($elemento->activo == 1){ ?>
				<div class="alert alert-success center-block">Sí</div>
				<?php }else{ ?>
				<div class="alert alert-danger center-block">No</div>
				<?php }?>
			</td>
			<td>
				<a href="index.php?seccion=Clientes&subseccion=form&id=<?=$elemento->id_cliente?>" title="Editar"><i class="fa fa-edit fa-2x"></i></a>
				<a href="index.php?seccion=Clientes&subseccion=listado&accion=remove&id=<?=$elemento->id_cliente?>" title="Eliminar" class="confirmar"><i class="fa fa-trash-o fa-2x"></i></a>
			</td>
		</tr>

		<? }?>

		<? }else{?>
		<tr>
			<td colspan="4">No hay secciones actualmente.</td>
		</tr>
		<? }?>
	</tbody>
	<tfoot>
		<tr>
			<th colspan="6">
				<div class="label label-warning">Temp: cliente que se ha registrado pero no ha llegado hacer un pedido o completar los datos de envío.</div>
			</th>
		</tr>
	</tfoot>
</table>
<script src="<?=_ROOT_.THEME_DIR?>js/pagination/jquery.simplePagination.js"></script>
<script>
$(document).ready(function(e) {
   $('#paginador-bottom').pagination({
		pages: <?=(int)$objeto->controller->num_paginas?>,
		currentPage: <?=(int)$objeto->controller->pagina_actual?>,
		hrefTextPrefix: 'index.php?seccion=Clientes&subseccion=listado&pagina='

	}); 
});
</script>
<div class="row">
	<div class="col-md-12">
    	<ul class="pagination pull-right" id="paginador-bottom"></ul>
    </div>
</div>