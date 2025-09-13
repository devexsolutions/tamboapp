<div class="row">
	<div class="col-md-12">
		<h3>Utilidades</h3>
	</div>
</div>
<hr>
<div class="row">
	<div class="col-md-2">
		<div class="form-group">
			<a class="btn btn-block btn-success actualizar-catalogo" data-toggle="tooltip" data-placement="left" title="Tooltip on left">Importar Catálogo</a>
		</div>
	</div>
	<div class="col-md-2">
		<div class="form-group">
			<a class="btn btn-block btn-warning eliminar-productos">Desactivar productos sin stock</a>
		</div>
	</div>
	<div class="col-md-2">
		<div class="form-group">
			<a class="btn btn-block btn-primary productos-sin-familias">Listado de productos sin familias</a>
		</div>
	</div>
	<div class="col-md-2">
		<div class="form-group">
			<a class="btn btn-block btn-danger productos-sin-categoria">Listado de productos sin categoría</a>
		</div>
	</div>
	<div class="col-md-2">
		<div class="form-group">
			<a class="btn btn-block btn-info productos-sin-imagenes">Listado de productos sin imágenes</a>
		</div>
	</div>
	<div class="col-md-12">
		<hr>
	</div>
	<form action="index.php?seccion=Envios&accion=generarArchivo" method="post">
		<div class="col-md-3 form-group">
			<input name="id_pedido" type="text" class="form-control" placeholder="id del pedido" required>
		</div>
		<div class="col-md-3">
			<button type="submit" class="btn btn-primary">Generar Archivo de Pedido</button>
		</div>
	</form>
	<?php if($objeto->controller->mostrar_newsletter === true) { ?>
	<div class="col-md-12">
		<hr>
		<div class="form-group">
			<a class="btn btn-info" href="index.php?seccion=Admin&subseccion=utilidades&generar-newsletter">Generar newsletter</a>
		</div>
	</div>
	</div>
	<?php }?>
</div><!-- FIN DIV.ROW-->

<div class="row">
	<div class="col-md-12 hidden" id="resultado-col">
		<h3>Resultado</h3>

		<div class="progress progress-striped active" id="progreso">
			<div class="progress-bar" role="progressbar" aria-valuenow="100" aria-valuemin="0" aria-valuemax="100" style="width: 100%">
				<span class="sr-only">45% completado</span>
			</div>
		</div>
		<div id="resultado">

		</div>
	</div>
</div>
