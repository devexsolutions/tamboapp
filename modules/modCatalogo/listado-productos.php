<form class="form-inline" role="form" method="post" action="index.php?seccion=Catalogo&subseccion=productos&tab=listado">
	<div class="form-group">
		<h3>Filtrar:</h3>
    </div>
  <div class="form-group">
    <label class="sr-only" for="nombre">Nombre de producto</label>
    <input type="text" class="form-control" id="nombre" name="nombre" placeholder="Nombre de producto" value="<?=$objeto->controller->filtros['nombre']?>">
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
  <div class="form-group">
  	<label class="sr-only" for="nombre">Nombre de producto</label>
    <input type="text" class="form-control" id="categoria" name="categoria-path" placeholder="Categoria"  value="<?=$objeto->controller->filtros['categoria']?>" disabled value="<?=$objeto->controller->filtros['categoria']?>">	
    <input type="hidden" class="form-control" id="categoria" name="categoria" placeholder="Categoria"  value="<?=$objeto->controller->filtros['categoria']?>"  value="<?=$objeto->controller->filtros['categoria']?>">	
    <a class="btn btn-default seleccionar-categoria"  data-toggle="modal" data-target="#categoriasAjax">Escoger</a>
    <input type="hidden" name="id_categoria" id="id_categoria" value="<?=$objeto->controller->filtros['id_categoria']?>">
  </div>
  
   <div class="form-group">
   	<select name="activo" class="form-control" >
		<option value="">Todos los productos</option>
		<option value="1" <?php if($objeto->controller->filtros['activo'] == 1){ ?> selected <?php }?>>Productos activos</option>
		<option value="2" <?php if($objeto->controller->filtros['activo'] == 2){ ?> selected <?php }?>>Productos inactivos</option>
    </select>
  </div>
   <div class="form-group">
   <label><input name="sin_ft" type="checkbox" value="1" <?php if (isset($objeto->controller->filtros['sin_ft'])) { ?> checked <?php }?>> Sin ficha técnica</label>
   <label><input name="sin_img" type="checkbox" value="1" <?php if (isset($objeto->controller->filtros['sin_img'])) { ?> checked <?php }?>> Sin imágenes</label>
   <label><input name="con_img" type="checkbox" value="1" <?php if (isset($objeto->controller->filtros['con_img'])) { ?> checked <?php }?>> Con imágenes</label>
	</div>
  <button type="submit" class="btn btn-primary" style="margin-left:10px">Filtrar</button>
</form>

<table class="table table-striped table-hover" id="listado_productos" data-suma="<?=($objeto->controller->filtros['num_results']*($objeto->controller->filtros['pagina']-1))?>">
    <thead>
        <tr>
            <th>Referencia</th>
            <th>Nombre web</th>
            <th>Nombre tambo</th>
            <th>Categoria web</th>
            <th>Categorias tambo</th>
            <th>Precio</th>
            <th>Precio Oferta</th>
            <th>¿Oferta?</th>
            <th>¿Imagen?</th>
            <th>¿Destacado?</th>
            <th>Prioridad</th>
            <th>Acciones</th>
        </tr>
    </thead>
    <tbody>
    <?php if($objeto->controller->listado){ ?>
    <?php foreach($objeto->controller->listado as $elemento){ ?>
    	<tr data-id_producto="<?=$elemento->id_producto?>">
        	<td><?=$elemento->referencia?></td>
            <td><?=$elemento->texto_web?></td>
            <td><?=$elemento->long_desc?></td>
            <td><?=$elemento->categoria?></td>
            <td><?=$elemento->familia?></td>
            <td align="center"><?=$elemento->precio?> &euro;</td>
            <td align="center"><?=$elemento->precio_oferta?> &euro;</td>
            <td align="center"><?=$elemento->oferta?></td>
           
            <td align="center"><?php if($elemento->id_img) echo 'S'; else echo 'N';?></td>
             <td align="center">
            	<input type="checkbox" name="destacado" id="destacado" class="form-control" <?php if(!$elemento->destacado) echo 'checked';?> data-id-producto="<?=$elemento->id_producto?>">
            </td>
			<td align="center">
				<select class="form-control sel-prioridad" data-id-producto="<?php echo $elemento->id_producto; ?>">
					<?php 
					for ($i=1; $i<=64; $i++) {
						echo "<option value=\"$i\"".($i==$elemento->prioridad ? ' selected' : '').">$i</option>";
					}
					?>
				</select>
			</td>
            <td>
            	<a href="index.php?seccion=Catalogo&subseccion=productos&tab=ficha&id=<?=$elemento->id_producto?>" title="Editar"><i class="fa fa-edit fa-2x"></i></a>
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
<script src="<?=_ROOT_.THEME_DIR?>js/pagination/jquery.simplePagination.js"></script>
<script>
$(document).ready(function(e) {
   $('#paginador-bottom').pagination({

                    pages: <?=(int)$objeto->controller->num_paginas?>,
                    currentPage: <?=(int)$_GET['pagina']?>,
                    hrefTextPrefix: 'index.php?seccion=Catalogo&subseccion=productos&tab=listado&pagina='

                }); 
});
</script>
<div class="row">
	<div class="col-md-12">
    	<ul class="pagination pull-right" id="paginador-bottom"></ul>
    </div>
</div>


<!-- MODAL DE EDICIÓN DE LAS CATEGORIAS -->
<div class="modal fade" id="categoriasAjax" role="dialog" aria-labelledby="myModalLabel" aria-hidden="true">
  <div class="modal-dialog">
    <div class="modal-content">
      <div class="modal-header">
        <button type="button" class="close" data-dismiss="modal" aria-hidden="true">×</button>
        <h4 class="modal-title">Escoger categoría</h4>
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
        <button type="button" class="btn btn-primary" id="choose-cat">Escoger</button>
      </div>
    </div>
  </div>
</div>



<script src="js/jstree/jstree.js"></script>
<script>
$.fn.textWidth = function(text, font) {
    if (!$.fn.textWidth.fakeEl) $.fn.textWidth.fakeEl = $('<span>').hide().appendTo(document.body);
    $.fn.textWidth.fakeEl.text(text || this.val() || this.text()).css('font', font || this.css('font'));
    return $.fn.textWidth.fakeEl.width();
};
$(function() {
	Categorias.init();
	
});

$('#choose-cat').on('click', function(){
	$node = $('#jstree').jstree(true).get_node("[id='"+$('#jstree').jstree("get_selected")+"']");
	if($node.data != 1){
		$path = $('#jstree').jstree(true).get_path("[id='"+$('#jstree').jstree("get_selected")+"']");
		$path.splice(0,1);
		
		$('input[name=categoria]').val($path.join(">>")).css('font-size','10px').width($('input[name=categoria]').textWidth());
		$('input[name=categoria-path]').val($path.join(">>")).css('font-size','10px').width($('input[name=categoria]').textWidth());
		$('input[name=id_categoria]').val($node.data);
	}else{
		$('input[name=id_categoria]').val('');
		$('input[name=categoria]').val('');
		$('input[name=categoria-path]').val('');
	}
	$('#categoriasAjax').modal('hide')
});
<?php if($objeto->controller->filtros['ordenar'] === true){ ?>

$('#listado_productos tbody tr').css('cursor', 'move');
	var fixHelper = function(e, ui) {
		ui.children().each(function() {
			$(this).width($(this).width());
		});
		return ui;
	};
	//drag and drop para listado de productos
	$('#listado_productos tbody').sortable({
		helper: fixHelper,
		start:function(event, ui){
			
			$(this).data("previndex", ui.item.index()+$('#listado_productos').data('suma'));

			
		},
		stop:function(event, ui){
			
		
			if(ui.item.index() != $(this).data("previndex")){
				var categoria = $('input[name=id_categoria]').val();
				var producto = ui.item.data("id_producto");
				var orden = ui.item.index()+$('#listado_productos').data('suma');
				var data = "orden="+orden+"&anterior="+$(this).data("previndex")+"&id_producto="+producto+"&id_categoria="+categoria;
				
				$(this).data("previndex", orden);
		
				
				$.ajax({
					type:"POST",
					data:data,
					url:"controllers/AjaxController.php?accion=ordenProducto",
					success: function(msg){
						$('#listado_productos tbody tr').removeClass('even');
						$('#listado_productos tbody tr').each(function(index, element) {
                      		if(index % 2 != 0)
								$(this).addClass('even');
							
							
                        });
					}
				});
			}
			
			
		}
	}).disableSelection();
<?php }?>
</script>
