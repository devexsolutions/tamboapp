<p>Formulario para la creación y modificación de noticias.</p>

<form name="newProyect" id="newProyect" role="form" action="<?=$objeto->controller->form_action?>" method="post" enctype="multipart/form-data">
	<div class="row">
		<div class="col-md-8">
			<input type="hidden" name="id_noticia" id="id_noticia" value="<?=$_GET['id']?>">
			<div class="form-group">
				<label for="titulo">Titulo:</label>
				<input type="text" name="titulo" id="titulo" class="form-control" value='<?=$objeto->controller->noticia->titulo?>'>
			</div>
			<div class="form-group">
				<label for="titulo">Subtitulo:</label>
				<input type="text" name="subtitulo" id="subtitulo" class="form-control" value='<?=$objeto->controller->noticia->subtitulo?>'>
			</div>
			<div class="form-group">
				<label for="resumen">Resumen (unas 30-40 palabras):</label>
				<textarea rows="3" name="resumen" id="resumen" class="tinymce" style="height:200px"><?=$objeto->controller->noticia->resumen?></textarea>
			</div>
			<hr>
			<div class="form-group">
				<label for="cuerpo">Cuerpo:</label>
				<textarea rows="3" name="cuerpo" id="cuerpo" class="tinymce" style="height:200px"><?=$objeto->controller->noticia->cuerpo?></textarea>
			</div>
			<div class="form-group">
				<label for="titulo">Meta título:</label>
				<input type="text" name="meta_titulo" id="meta_titulo" class="form-control" value='<?=$objeto->controller->noticia->meta_titulo?>'>
				<pre class="counter"><span id="counter1"></span> / 60</pre>
				<p style="display: inline;">caracteres. El máximo recomendado es de 60 para la mayoría de buscadores.</p>
			</div>
			<div class="form-group">
				<label for="titulo">Meta Descripcion:</label>
				<input type="text" name="meta_desc" id="meta_desc" class="form-control" value='<?=$objeto->controller->noticia->meta_desc?>'>
				<pre class="counter"><span id="counter2"></span> / 160</pre>
				<p style="display: inline;">caracteres. El máximo recomendado es de 60 para la mayoría de buscadores.</p>
			</div>
			<div class="form-group">
				<label for="titulo">Meta Keywords:</label>
				<input type="text" name="meta_keywords" id="meta_keywords" class="form-control" value='<?=$objeto->controller->noticia->meta_keywords?>'>
			</div>
			<div class="form-group">
				<label for="titulo">Url amigable:</label>
				<input type="text" name="url" id="url" class="form-control" value='<?=$objeto->controller->noticia->url?>'>
			</div>
			<div class="form-group">
				<label for="imagen">Imagen de cabecera(dimensiones recomendadas - 848x307 px):</label>
				<input type="file" name="imagen" id="imagen">
			</div>
			<hr>
			<? if($objeto->controller->noticia->imagen){?>
			<h4>Imagen de la noticia</h4>
			<img src="<?=_URL_IMG_NOTICIA_.$objeto->controller->noticia->id_noticia?>/<?=$objeto->controller->noticia->imagen?>-grande.jpg" class="img-responsive margin-bottom-40">
			<? }?>
		</div>
		<div class="col-md-4">
			<div class="form-group">
				<label>Categoría de la noticia</label>
				<select name="id_categoria" class="form-control">
					<option value="--">-- Escoja una opción --</option>
					<?php foreach($objeto->controller->categorias as $categoria){ ?>
					<option value="<?=$categoria->id_categoria?>" <?php if($objeto->controller->noticia->id_categoria == $categoria->id_categoria) {?> selected <?php }?>><?=$categoria->nombre?></option>
					<?php } ?>
				</select>
			</div>
			<p><strong>Categoria para los productos:</strong></p>
			<input type="hidden" name="id_categoria_productos" id="id_cat" value="<?=$objeto->controller->noticia->id_categoria_productos?>">
			<div id="jstree">
				<ul>
					<li data-id="0">Inicio</li>
				</ul>
			</div>
		</div>
		<div class="col-lg-12" style="clear:both">
			<button type="submit" class="btn btn-success pull-left"><?=$objeto->controller->btn_title?></button>&nbsp;&nbsp;
		</div>
	</div>
</form>
<script src="js/jstree/jstree.js"></script>
<script>
	$(document).ready(function(){
		$jstree.init();
	})
</script>
<script>
	$(document).ready(function(){

		if(!$('input[name=url]').val()){
			$('input[name=titulo]').on('keyup change', function(e) {
				$('input[name=meta_titulo]').val($(this).val())
				$('input[name=url]').val(normalize($(this).val())+'.html');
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
	})

</script>
