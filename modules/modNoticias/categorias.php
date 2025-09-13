
<a data-toggle="modal" data-target="#modalCategorias">Crear Categoría</a>
<div class="alert alert-success info" style="display:none;"><?=$_SESSION[_SESSION_NAME_]->msg?></div>
<table class="table table-hover table-bordered table-striped">
	<thead>
		<tr>
			<th>Nombre</th>
			<th>Meta Título</th>
			<th>Acciones</th>
		</tr>
	</thead>
	<tbody>
		<? if($objeto->controller->listado){

	foreach ($objeto->controller->listado as $elemento){ ?>

		<tr>
			<td><?=$elemento->nombre?></td>
			<td><?=$elemento->meta_titulo?></td>
			<td width="10%">
				<a data-toggle="modal" data-target="#modalCategorias" title="Editar" data-categoria="<?=$elemento->id_categoria?>"><i class="fa fa-edit fa-2x"></i></a>
				<a href="index.php?seccion=Noticias&subseccion=categorias&accion=eliminar&id=<?=$elemento->id_categoria?>" title="Eliminar" class="confirmar"><i class="fa fa-trash-o fa-2x"></i></a>
			</td>
		</tr>

		<? }?>

		<? }else{?>
		<tr>
			<td colspan="4">No hay categorias actualmente.</td>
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
<script>
	$(document).ready(function(){

		if(!$('input[name=url]').val()){
			$('input[name=nombre]').on('keyup change', function(e) {
				$('input[name=meta_titulo]').val($(this).val())
				$('input[name=url]').val(normalize($(this).val())+'/');
			});
		}
		$('#meta_titulo').simplyCountable({
			counter: '#counter1',
			countType: 'characters',
			maxCount: 60,
			countDirection: 'up'
		});
		$('#meta_desc').simplyCountable({
			counter: '#counter2',
			countType: 'characters',
			maxCount: 160,
			countDirection: 'up'
		});

		$('[data-target="#modalCategorias"]').on('click',function(){
			$form = $('form[name=categorias]');
			$form[0].reset();
			if($(this).data('categoria')){
				$.get('index.php?seccion=Noticias&subseccion=categorias&accion=get-categoria&id_categoria='+$(this).data('categoria'),function(data){
					$form.find('input[name=id_categoria]').val(data.id_categoria)
					$form.find('input[name=nombre]').val(data.nombre)
					$form.find('input[name=meta_titulo]').val(data.meta_titulo)
					$form.find('input[name=meta_desc]').val(data.meta_desc)
					$form.find('input[name=meta_keywords]').val(data.meta_keywords)
					$form.find('input[name=url]').val(data.url)
				})
			}
		})
	})

</script>
