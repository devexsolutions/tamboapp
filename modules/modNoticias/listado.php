<div class="alert alert-success info" style="display:none;"><?=$_SESSION[_SESSION_NAME_]->msg?></div>
<table class="table table-hover table-bordered table-striped">
<thead>
	<tr>
		<th>Titulo</th>
		<th>Resumen</th>
		<th>Fecha de publicación</th>
		<th>Acciones</th>
	</tr>
</thead>
<tbody>
<? if($objeto->controller->listado){

	foreach ($objeto->controller->listado as $elemento){ ?>

	<tr>
		<td><?=$elemento->titulo?></td>
		<td><?=$elemento->resumen?></td>
		<td><?=$elemento->fecha_publicacion?></td>
		<td width="10%">
			<a href="index.php?seccion=Noticias&subseccion=form&id=<?=$elemento->id_noticia?>" title="Editar"><i class="fa fa-edit fa-2x"></i></a>
			<a href="index.php?seccion=Noticias&subseccion=listado&accion=eliminar&id=<?=$elemento->id_noticia?>" title="Eliminar" class="confirmar"><i class="fa fa-trash-o fa-2x"></i></a>
		</td>
	</tr>

	<? }?>

<? }else{?>
<tr>
	<td colspan="4">No hay noticias actualmente.</td>
</tr>
<? }?>
</tbody>

</table>

<? if(isset($_SESSION[_SESSION_NAME_]->msg) && !empty($_SESSION[_SESSION_NAME_]->msg)){?>

<script type="text/javascript">
$(document).ready(function(e) {
	$('.info').fadeIn('fast').delay(1300).remove($(this));
});
</script>

<? unset($_SESSION[_SESSION_NAME_]->msg); }?>
