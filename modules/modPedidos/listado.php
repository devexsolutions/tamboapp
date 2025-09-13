<form class="form-inline" role="form" method="post" action="index.php?seccion=Pedidos&subseccion=listado">
	<div class="form-group">
		<h3>Filtrar:</h3>
    </div>
	<div class="form-group">
		<div class='input-group date' id="dt1">
			<input type="text" name="fecha_pedido" class="form-control" placeholder="Fecha pedido" autocomplete="off" value="<?php echo $objeto->controller->fecha_pedido; ?>" />
			<span class="input-group-addon">
				<i class="fa fa-calendar" arian-hide="true"></i>
			</span>
		</div>
	</div>
	<div class="form-group">
		<div class='input-group date' id="dt2">
			<input type="text" name="fecha_entrega" class="form-control" placeholder="Fecha entrega" autocomplete="off" value="<?php echo $objeto->controller->fecha_entrega; ?>" />
			<span class="input-group-addon">
				<i class="fa fa-calendar" arian-hide="true"></i>
			</span>
		</div>
	</div>
	<div class="form-group">
		<label class="sr-only" for="estado">Estado</label>
		<select name="estado" class="form-control">
			<option value="">Estado</option>
			<?php 
			if (!empty($objeto->controller->estados)) {
				foreach ($objeto->controller->estados as $item) {
					$selected = $item->id_estado == $objeto->controller->estado ? 'selected=' : '';
					echo "<option value=\"$item->id_estado\" $selected>$item->nombre</option>";
				}
			}
			?>
		</select>
	</div>
		<div class="form-group">
		<label class="sr-only" for="franja">Franja</label>
		<select name="franja" class="form-control">
			<option value="">Franja</option>
				<option value="-1">Todo el día</option>
					<?php foreach($objeto->franjas_hoy as $franja){ 
					$selected = $franja->id == $objeto->controller->franja ? 'selected=' : '';
					?>
					<option value="<?=$franja->id?>" <?=$selected ?>>De <?=$franja->inicio?>:00 a <?=$franja->fin?>:00 - <?=$franja->tipo?></option>
					<?php }?>
		</select>
	</div>
	
	<button type="submit" class="btn btn-success"><i class="fa fa-search" arian-hidden="true"></i> Filtrar</button>
	<a href="/azuanet/?seccion=Pedidos&subseccion=listado&accion=borrar-filtros" class="btn btn-danger"><i class="fa fa-times" arian-hidden="true"></i> Borrar filtros</a>
</form>

<table class="table table-hover table-bordered">
<thead>
	<tr>
    	<th>#</th>
    	<th>Cliente</th>
        <th>Email</th>
        <th>Método de pago</th>
		<th width="10%">Importe</th>
        <th>¿PAGADO?</th>
        <th>Franja de entrega</th>
        <th width="4%">Estado</th>
        <th>Acciones</th>
    </tr>
</thead>
<tbody>
<? if($objeto->controller->listado){
	
	foreach ($objeto->controller->listado as $elemento){;?>
    <?php
		switch($elemento->id_estado){
			
			case 1:
				$div = 'alert-warning';
				break;
			case 2:
			case 7:
				$div = 'alert-success';
				break;
			default:
				$div = 'alert-danger';
				break;	
			
		}
	?>
    <tr>
    	<td><?=$elemento->id_pedido?></td>
    	<td><?=$elemento->cliente->nombre. " ".$elemento->cliente->apellidos?></td>
        <td><?=$elemento->cliente->email?></td>
        <td><strong><?=ucfirst(strtolower($elemento->metodo_pago))?></strong> <br> Hecho el:  <?=date("d-m-Y H:i:s", strtotime($elemento->fecha_pedido))?> </td>
		<td><?=number_format($elemento->total-$elemento->reembolso,2)?> €</td>
        <td>
       		<?php if($elemento->pagado){ ?>
            <div class="alert alert-success">SÍ</div>
            <?php }else{?>
            <div class="alert alert-danger">NO</div>
            <?php }?>
        </td>
        <td>De <?=$elemento->franja->inicio?>:00 a <?=$elemento->franja->fin?>:00 el <?=date("d-m-Y", strtotime($elemento->fecha_entrega))?></td>
        <td><div class="alert <?=$div?>"><?=utf8_encode($elemento->estado)?></div></td>
         <td><?=($elemento->tipo == 'recogida') ? 'Recogida en tienda' : 'Envío a domicilio'?></td>
        <td>
        	<a href="index.php?seccion=Pedidos&subseccion=form&id=<?=$elemento->id_pedido?>" title="Editar"><i class="fa fa-edit fa-2x"></i></a>
            <a href="index.php?seccion=Pedidos&subseccion=listado&accion=eliminar-pedido&id=<?=$elemento->id_pedido?>" class="confirmar" title="Eliminar"><i class="fa fa-trash-o fa-2x"></i></a>
		</td>
    </tr>
    
    <? }?>

<? }else{?>
<tr>
	<td colspan="6">No hay pedidos actualmente.</td>
</tr>
<? }?>
</tbody>

</table>
<script src="<?=_ROOT_.THEME_DIR?>js/pagination/jquery.simplePagination.js"></script>
<script>
$(document).ready(function(e) {
   $('#paginador-bottom').pagination({
		pages: <?=(int)$objeto->controller->num_paginas?>,
		currentPage: <?=(int)$objeto->controller->pagina_actual?>,
		hrefTextPrefix: 'index.php?seccion=Pedidos&subseccion=listado&pagina='

	});
	
	$('#dt1, #dt2').datepicker({
		autoclose: true,
		todayHighlight: true,
		format: "dd-mm-yyyy",
		language: "es",
		weekStart: 1
	});
});
</script>
<div class="row">
	<div class="col-md-12">
    	<ul class="pagination pull-right" id="paginador-bottom"></ul>
    </div>
</div>