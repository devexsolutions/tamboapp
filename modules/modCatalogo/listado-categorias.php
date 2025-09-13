<a class="btn btn-info ordenar-categorias" data-toggle="modal" data-target="#categoriasAjax">Ordenar categorias</a>

<table class="table table-hover table-bordered" id="tabla-extended">
	<thead>
		<tr>
			<th>#</th>
			<th>Códigos Tambo [S/G/F]</th>
			<th>Nombre</th>
			<th>Categoria web padre</th>
			<th>Categorias tambo</th>
			<th>Activa</th>
			<th>Acciones</th>
		</tr>
	</thead>
	<tbody>
		<?php if($objeto->controller->listado){ ?>
		<?php foreach($objeto->controller->listado as $elemento){ ?>
		<tr>
			<td><?=$elemento->id_cat_web?></td>
			<td><?=$elemento->seccion?>/<?=$elemento->grupo?>/<?=$elemento->familia?></td>
			<td><?=$elemento->nombre?></td>
			<td><?=$elemento->categoria?></td>
			<td><?=$elemento->ruta?></td>
			<td><input type="checkbox" class="form-control switch-cat" data-id-cat-web="<?php echo $elemento->id_cat_web ?>" <?php if ($elemento->publicada) echo 'checked'; ?>></td>
			<td>

				<a title="Editar" data-id-tambo="<?=$elemento->id_tambo?>" data-id-cat-web="<?=$elemento->id_cat_web?>" data-toggle="modal" data-placement="top" data-original-title="Editar" data-target="#categoriasAjax" class="tooltip-enlace"><i class="fa fa-edit fa-2x"></i></a>

				<!--<a href="index.php?seccion=Catalogo&subseccion=productos&accion=eliminar-producto&id=<?=$elemento->id_producto?>" title="Eliminar" class="confirmar"><i class="fa fa-trash-o fa-2x"></i></a>-->
			</td>
		</tr>
		<?php }?>
		<?php }else{?>
		<tr>
			<td colspan="5">NO HAY PRODUCTOS ACTUALMENTE</td>
		</tr>
		<?php } ?>
	</tbody>
</table>

<!-- MODAL DE EDICIÓN DE LAS CATEGORIAS -->
<div class="modal fade" id="categoriasAjax" role="dialog" aria-labelledby="myModalLabel" aria-hidden="true">
	<div class="modal-dialog">
		<div class="modal-content">
			<div class="modal-header">
				<button type="button" class="close" data-dismiss="modal" aria-hidden="true">×</button>
				<h4 class="modal-title">Asociar categoria</h4>
			</div>
			<div class="modal-body">
				<div id="form">
				</div>
				<div id="jstree">
					<ul>
						<li data-id="0">Inicio</li>
					</ul>
				</div>
			</div>
			<div class="modal-footer">
				<button type="button" class="btn btn-primary" id="save-cat">Guardar</button>
			</div>
		</div>
	</div>
</div>



<script src="js/jstree/jstree.js"></script>
<script>

	$(function() {
		Categorias.init();
		$('#tabla-extended').dataTable({
			"aaSorting": [
				[0, "asc"]
			]

		});
	});

	$('#save-cat').bind('click', function(){

		Categorias.guardar($(this).data('id-tambo'),$(this).data('id-cat-web'));

	});
	
	$('.switch-cat').on('change', function() {
		var self = $(this),
			action = self.is(':checked') ? 'activar' : 'desactivar',
			msg = '¿Quieres {action} esta categoría?';
		
		if (confirm(msg.replace(/{action}/, action))) {
			$.ajax({
				type:"POST",
				url:"controllers/AjaxController.php?accion=switch-cat",
				data: {idc : self.data('id-cat-web'), val : self.is(':checked')}
			});
		}
	});
</script>
