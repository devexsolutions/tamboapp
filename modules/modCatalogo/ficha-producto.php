<?php $producto= $objeto->controller->producto ?>
<a class="btn btn-primary btn-lg" href="<?=$_SESSION['url-back']?>">Volver al listado</a>
<form name="newProyect" id="newProyect" role="form" action="<?=$objeto->controller->form_action?>" method="post" enctype="multipart/form-data">

	<div class="col-lg-12 bhoechie-tab-container margin-bottom-20">
		<div class="col-lg-2 col-lg-2 col-sm-2 col-xs-2 bhoechie-tab-menu">
			<div class="list-group">
				<a href="#" class="list-group-item active text-center">
					<i class="fa fa-info-circle fa-3x"></i>
					<br/>Información general
				</a>
				<?php if(isset($_GET[ 'id'])) { ?>
				<a href="#" class="list-group-item text-center">
					<i class="fa fa-picture-o fa-3x"></i>
					<br/>Imágenes
				</a>
				<a href="#" class="list-group-item text-center">
					<i class="fa fa-google-plus-square fa-3x"></i>
					<br/>Seo
				</a>
				<a href="#" class="list-group-item text-center">
					<i class="fa fa-file-text fa-3x"></i>
					<br/>Ficha técnica
				</a>
				<?php }?>
			</div>
		</div>
		<div class="col-lg-9 col-lg-9 col-sm-9 col-xs-9 bhoechie-tab">
			<!-- flight section -->
			<div class="bhoechie-tab-content active">
				<h2>Información general</h2>

				<input type="hidden" name="id_producto" id="id_producto" value="<?=$producto->id_producto?>">
				<input type="hidden" name="id_cat_web" id="id_cat_web" value="<?=$producto->id_cat_web?>">
				<div class="form-group col-md-6">
					<label for="short_desc">Nombre para la web: (<small>Nombre tambo: <?=$producto->long_desc?></small>)</label>
					<input type="text" name="texto_web" id="texto_web" class="form-control" value="<?=$producto->texto_web?>">

				</div>

				<div class="form-group col-lg-3 col-sm-6 col-md-6">
					<label for="precio">Precio:</label>
					<input type="text" name="precio" id="precio" class="form-control" value="<?=$producto->precio?>">
				</div>
				<div class="form-group col-lg-3 col-sm-6 col-md-6">
					<label for="precio_oferta">Precio en oferta:</label>
					<input type="text" name="precio_oferta" id="precio_oferta" class="form-control" value="<?=$producto->precio_oferta?>">
				</div>
				<div class="form-group col-lg-3 col-sm-6 col-md-6">
					<label for="texto_etiquetas">Texto para las etiquetas:</label>
					<input type="text" name="texto_etiquetas" id="texto_etiquetas" class="form-control" value="<?=$producto->texto_etiquetas?>">
				</div>
				<div class="form-group col-lg-3 col-sm-6 col-md-6">
					<label for="unidad_etiquetas">Unidad para las etiquetas:</label>
					<input type="text" name="unidad_etiquetas" id="unidad_etiquetas" class="form-control" value="<?=$producto->unidad_etiquetas?>">
				</div>
				<div class="form-group col-md-2">
					<label for="iva">% IVA:</label>
					<input type="text" name="iva" id="iva" class="form-control" value="<?=$producto->iva?>">
				</div>
				<div class="form-group col-md-2">
					<label for="max_uds_pedido">Max Uds/pedido:</label>
					<input type="number" name="max_uds_pedido" id="max_uds_pedido" class="form-control" value="<?=$producto->max_uds_pedido?>" min="0" max="99">
					<span class="label label-success">0 para no limitar</span>
				</div>
				<div class="form-group col-md-2">
					<label for="max_uds_pedido">Limite múltiplo:</label>
					<input type="number" name="limite_multiplo" id="limite_multiplo" class="form-control" value="<?=$producto->limite_multiplo?>" min="1" max="99">
				</div>
				<div class="form-group col-lg-6 col-sm-6 col-md-6">
					<div class="form-group col-lg-4">
						<label for="oferta" style="width:100%">¿Oferta?:</label>
						<div class="radio">
							<label>
								<input type="radio" name="oferta" id="oferta" value="S" <?php if($producto->oferta == 'S'){ ?> checked <?php } ?>>Sí
							</label>
						</div>
						<div class="radio">
							<label>
								<input type="radio" name="oferta" id="oferta" value="N" <?php if($producto->oferta == 'N'){ ?> checked <?php } ?>>No
							</label>
						</div>


					</div>
					<div class="form-group col-lg-4">
						<label for="activo" style="width:100%">Activo:</label>
						<div class="radio">
							<label>
								<input type="radio" name="activo" id="activo" value="1" <?php if($producto->activo == '1'){ ?> checked <?php } ?>>Sí
							</label>
						</div>
						<div class="radio">
							<label>
								<input type="radio" name="activo" id="activo" value="0" <?php if($producto->activo == '0'){ ?> checked <?php } ?>>No
							</label>
						</div>
					</div>
					<div class="form-group col-lg-4">
						<label for="activo" style="width:100%">Prioridad:</label>
						<select class="form-control" name="prioridad" data-id-producto="<?php echo $elemento->id_producto; ?>">
							<?php 
							for ($i=1; $i<=64; $i++) {
								echo "<option value=\"$i\"".($i==$producto->prioridad ? ' selected' : '').">$i</option>";
							}
							?>
						</select>
					</div>

				</div>
				
				<div class="row margin-bottom-40">
					<div class="col-lg-6">
						<label>
							<input type="checkbox" name="venta_peso" value="1" <?php if ($producto->venta_peso) echo 'checked'?>> Venta por peso
						</label>
						<div class="row wr-venta-peso" <?php if ($producto->venta_peso) echo 'style="display:block"' ?>>
							<div class="form-group col-md-3">
								<span for="venta_peso_min">Mínimo (Kg):</span>
								<input type="text" name="venta_peso_min" class="form-control w60px" value="<?php echo $producto->venta_peso_min ?>">
							</div>
							<div class="form-group col-md-3">
								<span for="venta_peso_max">Máximo (Kg):</span>
								<input type="text" name="venta_peso_max" class="form-control w60px" value="<?php echo $producto->venta_peso_max ?>">
							</div>
							<div class="form-group col-md-3">
								<span for="venta_peso_max">Incremento:</span>
								<input type="text" name="venta_peso_inc" class="form-control w60px" value="<?php echo $producto->venta_peso_inc ?>">
							</div>
						</div>
					</div>
				</div>
				
				<div class="row margin-bottom-40">
					<div class="col-lg-6">
						<h4>Categorias</h4>
						<p><strong>Familia Tambo:</strong> <?=$producto->familia?></p>
						<p><strong>Categoria web:</strong></p>
						<div id="jstree">
							<ul>
								<li data-id="0">Inicio</li>
							</ul>
						</div>
					</div>
					<?php if($producto->ean){ ?>
					<div class="col-lg-6">
						<h3>EAN del producto</h3>
						<table>
							<tbody>
								<?php foreach($producto->ean as $ean){ ?>
								<tr>
									<td><?=$ean->ean?></td>
								</tr>
								<?php }?>
							</tbody>
						</table>
					</div>
					<?php }?>
				</div>


			</div>
			<!-- imagenes section -->

			<div class="bhoechie-tab-content">

				<h2>Subir imagen</h2>
				<div class="row">
					<div class="form-group col-lg-3">
						<label for="imagen">Añadir image:</label>
						<span class="btn btn-info btn-file form-control">
							Escoger<input type="file" name="imagen" id="imagen" />
						</span>
					</div>
					<div class="form-group col-lg-2" id="selected-img">
						<label></label>
						<h4 class="text-warning"></h4>
					</div>
					<div class="form-group col-lg-2">
						<label for="titulo">Título para la imagen</label>
						<input type="text" name="title" id="title" class="form-control" placeholder="Título para la imagen" value="<?=$producto->short_desc?>">

					</div>

					<div class="form-group col-lg-2">
						<button id="upload" class="btn btn-info pull-left" style="margin-top: 25px;">Subir imagen</button>
						<button id="get_aecoc_img" class="btn btn-info pull-left" style="margin-top: 25px;" data-id="<?php echo $producto->id_producto; ?>">Actualizar imagen</button>
					</div>
					<div class="col-lg-2">
						<img class="responsive" id="busy" src="css/images/loading.gif">
					</div>
					<hr class="col-lg-12">
				</div>
				<h2>Galeria de imágenes del producto</h2>
				<div class="row" id="galeria"></div>

			</div>

			<!-- seo section -->
			<div class="bhoechie-tab-content">
				<h2>Posicionamiento en buscadores</h2>
				<div class="row">
					<div class="form-group col-lg-6">
						<label for="meta_titulo">Meta título:</label>
						<input type="text" name="meta_titulo" id="meta_titulo" class="form-control" value="<?=$producto->meta_titulo?>">
					</div>
					<div class="form-group col-lg-6">
						<label for="meta_desc">Meta descripción:</label>
						<input type="text" name="meta_desc" id="meta_desc" class="form-control" value="<?=$producto->meta_desc?>">
					</div>
					<div class="form-group col-lg-6">
						<label for="meta_keys">Meta keywords:</label>
						<input type="text" name="meta_keys" id="meta_keys" class="form-control" value="<?=$producto->meta_keys?>">
					</div>
					<div class="form-group col-lg-6">
						<label for="url">Url amigable:</label>
						<input type="text" name="url" id="url" disabled class="form-control" value="<?=$producto->url?>">
					</div>
				</div>
			</div>
			<!-- ficha técnica-->
			<div class="bhoechie-tab-content">
				<h2>Ficha técnica</h2>
				<p>En caso de existir valores en los tres campos, el orden de preferencia es texto > pdf > imagen</p>
				<div class="row">
					<div class="form-group col-lg-6">
						<label for="meta_titulo">Imagen:</label>
						<input type="file" name="ficha_tecnica_imagen" id="ficha_tecnica_imagen" class="form-control margin-bottom-20">
						<?php if($producto->ficha_tecnica->imagen){?>
						<a class="btn btn-info" data-target="#modalFichaTecnica" data-toggle="modal" data-tipo="imagen" data-href="<?=_URL_IMG_PRODUCTO_.$_GET['id']."/".$producto->ficha_tecnica->imagen?>">Ver Imagen</a>
						<a class="btn btn-danger" href="index.php?seccion=Catalogo&subseccion=productos&tab=ficha&accion=eliminar-imagen-tecnica&id=<?=$_GET['id']?>">Eliminar Imagen</a>
						<?php }?>
					</div>
					<div class="form-group col-lg-6">
						<label for="meta_desc">Fichero PDF:</label>
						<input type="file" name="ficha_tecnica_pdf" id="ficha_tecnica_pdf" class="form-control margin-bottom-20">
						<?php if($producto->ficha_tecnica->pdf){?>
						<a class="btn btn-info" data-target="#modalFichaTecnica" data-toggle="modal" data-tipo="pdf" data-href="<?=_URL_IMG_PRODUCTO_.$_GET['id']."/".$producto->ficha_tecnica->pdf?>">Ver PDF</a>
						<a class="btn btn-danger" href="index.php?seccion=Catalogo&subseccion=productos&tab=ficha&accion=eliminar-pdf-tecnica&id=<?=$_GET['id']?>">Eliminar PDF</a>
						<?php }?>
					</div>

					<div class="form-group col-lg-12">
						<label for="url">Texto:</label>
						<textarea class="tinymce" name="ficha_tecnica_texto"><?=$producto->ficha_tecnica->texto?></textarea>
					</div>
				</div>
			</div>
		</div>

	</div>
	<div class="col-lg-12 margin-bottom-20" style="clear:both">
		<button type="submit" class="btn btn-success pull-left">
			<?=$objeto->controller->btn_title?></button>&nbsp;&nbsp;
	</div>
</form>

<!-- Modal -->
<div class="modal fade" id="modalFichaTecnica" tabindex="-1" role="dialog" aria-labelledby="myModalLabel" aria-hidden="true">
	<div class="modal-dialog">
		<div class="modal-content">
			<div class="modal-header">
				<button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>
				<h4 class="modal-title" id="myModalLabel">Ficha Técnica</h4>
			</div>
			<div class="modal-body">

			</div>
		</div>
	</div>
</div>
<script>
	$(document).on('click', 'a[data-target="#modalFichaTecnica"]', function(){
		tipo = $(this).data('tipo');
		href = $(this).data('href');
		$modal_body = $('#modalFichaTecnica div.modal-body');
		$modal_body.html('');
		if(tipo == 'pdf'){
			$('<iframe>', {
				src: href,
				id:  'myFrame',
				frameborder: 0,
				width:'100%',
				height:'600px',
				scrolling: 'no'
			}).appendTo('#modalFichaTecnica div.modal-body');
		}else{
			$('<img>', {
				src: href,
				width:'100%',
			}).appendTo('#modalFichaTecnica div.modal-body');
		}
	});
</script>
<script type="text/x-tmpl" id="galeria-template">

	{% for (var i=0, imagen; imagen=o.imagenes[i]; i++) { %}
	<article class="col-xs-12 col-sm-6 col-md-6 col-lg-3">
		<div class="panel panel-default">
			<div class="panel-body">
				<a href="{%=imagen.large%}" title="{%=o.producto%}" class="zoom" data-title="{%=o.producto%}" data-footer="{%=imagen.titulo%}" data-type="image" data-toggle="lightbox">
				<img src="{%=imagen.medium%}" alt="Food Portfolio" />
				<span class="overlay"><i class="fa fa-arrows-alt"></i></span>
	</div>
			<div class="panel-footer">
				<h4><a href="#" title="Food Portfolio">{%=imagen.titulo%}</a></h4>
				<span class="pull-right">
					<i class="fa fa-times-circle fa-2x eliminar-imagen confirmar" data-id="{%=imagen.id_img%}"></i>
	</span>
	</div>
	</div>
	</article>
	{% } %}
</script>


<script>
	$(document).ready(function (e) {
		$("div.bhoechie-tab-menu>div.list-group>a").click(function (e) {
			e.preventDefault();
			$(this).siblings('a.active').removeClass("active");
			$(this).addClass("active");
			var index = $(this).index();
			$("div.bhoechie-tab>div.bhoechie-tab-content").removeClass("active");
			$("div.bhoechie-tab>div.bhoechie-tab-content").eq(index).addClass("active");
		});

	});
</script>
<script src="//rawgithub.com/ashleydw/lightbox/master/dist/ekko-lightbox.js"></script>

<script type="text/javascript" src="js/bootstrap.file-input.js"></script>
<script src="js/jstree/jstree.js"></script>
<script>
	$(document)
		.on('change', '.btn-file :file', function() {
		var input = $(this),
			numFiles = input.get(0).files ? input.get(0).files.length : 1,
			label = input.val().replace(/\\/g, '/').replace(/.*\//, '');
		input.trigger('fileselect', [numFiles, label]);
	});


	$('.btn-file :file').on('fileselect', function(event, numFiles, label) {
		$('div#selected-img h4').html("");
		$('div#selected-img label').html("Imagen escogida");
		$('div#selected-img h4').html(label);
	});

	$(document).delegate('*[data-toggle="lightbox"]', 'click', function(event) {
		event.preventDefault();
		$(this).ekkoLightbox();
	});
	$(function() {
		$('#jstree')
		// listen for event
			.on('changed.jstree', function (e, data) {
			var i, j, r = [];
			for(i = 0, j = data.selected.length; i < j; i++) {
				r.push(data.instance.get_node(data.selected[i]).text);
			}
			if(data.node)
				$('#id_cat_web').val(data.node.data);

		})
		// create the instance
			.jstree({

			"core" : {
				// so that create works
				"check_callback" :function (op) {
					if(op === 'delete_node') { return confirm('¡¡ ATENCIÓN !! Si borra esta categoria, se borrarán todas las subcategorias asociadas. Los productos asociados a esta categoria y/o subcategorias quedarían igualmente sin asignar'); }
				},
				'data' : {
					'url' : 'controllers/AjaxController.php?accion=get-categorias&id_producto=<?=$producto->id_producto?>',
					'data' : function (node) {

						return { 'id' : node.id };
					}
				}
			},

			"plugins" : [ "contextmenu","html_data", "json_data"]
		}).bind("delete_node.jstree", function(e, data) { //
			var id_categoria = data.node.data;

			$.ajax({
				type:"POST",
				url:"controllers/AjaxController.php?accion=del-cat",
				data:"id_categoria="+id_categoria,
				success: function(msg){
					window.location.reload(true);
				}
			});

		}).bind("rename_node.jstree", function(e, data) {
			var id_categoria = data.node.data;
			var node = data.node;
			var id = '#'+node.id;
			var padre = $('#jstree').jstree().get_node($('#'+data.node.parent));
			var id_padre = padre.data;
			var data = "id_padre="+id_padre+"&nombre="+data.text+"&id_cat="+id_categoria;
			//hacemos una llamada ajax para crear la categoria
			$.ajax({
				type:"POST",
				url:"controllers/AjaxController.php?accion=crear-cat",
				data:data,
				success: function(msg){
					$('#id_cat_web').val(msg);
					node.data = msg;
					$(node).data('id', msg);
				}
			});

		});


	});

	$(function() {
		$('.tooltip-enlace').click(function(e) {
			$('#save-cat').data('id-tambo',$(this).data('id-tambo'));
		});
	});

	$(document).ready(function(e) {

		$.ajax({
			type:"POST",
			url:"controllers/AjaxController.php?accion=listar-imagenes",
			data:"referencia=<?=$_GET['id']?>",
			success: function(msg){

				if(msg.imagenes){
					msg.producto = $('#long_desc').val();
					document.getElementById("galeria").innerHTML = tmpl("galeria-template", msg);

				}
			}

		});

		$('#upload').click(function(e) {
			e.preventDefault();
			uploadAjax($('#id_producto').val());
		});

		$('[name=venta_peso]').on('change', function() {
			$('.wr-venta-peso').slideToggle('fast');
		});
	});

	$(document).on('click', '.eliminar-imagen ', function(){
		id = $(this).data('id');
		$.ajax({
			type:"POST",
			url:"controllers/AjaxController.php?accion=eliminar-imagen",
			async:true,
			data:"id_img="+id+'&referencia='+$('#id_producto').val(),
			success: function(msg){
				if(msg.imagenes){
					msg.producto = $('#long_desc').val();
					document.getElementById("galeria").innerHTML = tmpl("galeria-template", msg);
				} else
					$('#galeria').html('');
			}
	   });
	});
	
	$('#get_aecoc_img').on('click', function(e) {
		e.preventDefault();
		var self = $(this);
		self.text('Por favor espere...');
		$.ajax({
			type:"POST",
			url:"controllers/AjaxController.php?accion=get-aecoc-img",
			async:true,
			data: {idp : self.data('id')},
			dataType: 'json',
			success: function(response) {
				self.text('Actualizar imagen');
				if (response.msg != '') {
					alert(response.msg);
					if (!response.error) {
						window.location.reload();
					}
				}
			}
	   });
	});

	function uploadAjax(referencia){

		var inputFileImage = document.getElementById('imagen');

		var file = inputFileImage.files[0];

		var data = new FormData();
		data.append('archivo',file);
		data.append('referencia',referencia);
		data.append('titulo',$('#title').val());
		var url = "controllers/AjaxController.php?accion=subir-imagen";

		$.ajax({

			url:url,

			type:'POST',

			contentType:false,

			data:data,

			processData:false,

			async: false,

			cache:false,
			beforeSend: function() {

			$("img#busy").show();

		},

			   complete: function() {

			$("img#busy").hide();

		},

			success: function( msg ){
				document.getElementById("galeria").innerHTML = tmpl("galeria-template", msg);
				$('#selected-img h4').html('');
				$('#imagen').val('');
			}
		});
	
	}

</script>
