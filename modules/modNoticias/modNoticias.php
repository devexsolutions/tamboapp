<div class="panel panel-success">
	<div class="panel-heading">
		<h3 class="panel-title grab"><?=$objeto->controller->center_title?></h3>
	</div>
	<div class="panel-body">
		<? include "modules/modNoticias/".$_GET['subseccion'].'.php'?>
	</div>
</div>


<script type="text/javascript" src="modules/modNoticias/modNoticias.js"></script>
<!-- Modal -->
<form method="post" action="index.php?seccion=Noticias&subseccion=categorias&accion=guardar" name="categorias">
	<div class="modal fade" id="modalCategorias" tabindex="-1" role="dialog" aria-labelledby="myModalLabel">
		<div class="modal-dialog" role="document">
			<div class="modal-content">
				<div class="modal-header">
					<button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>
					<h4 class="modal-title" id="myModalLabel">Categorias</h4>
				</div>
				<div class="modal-body">
					<div class="form-group">
						<label>Nombre</label>
						<input type="hidden" name="id_categoria" id="id_categoria">
						<input type="text"  name="nombre" class="form-control">
					</div>
					<div class="form-group">
						<label>Meta Título</label>
						<input type="text"  name="meta_titulo" id="meta_titulo" class="form-control">
						<pre class="counter"><span id="counter1"></span> / 60</pre>
						<p style="display: inline;">caracteres. El máximo recomendado es de 60 para la mayoría de buscadores.</p>
					</div>
					<div class="form-group">
						<label>Meta descripcion</label>
						<input type="text"  name="meta_desc" id="meta_desc" class="form-control">
						<pre class="counter"><span id="counter2"></span> / 160</pre>
						<p style="display: inline;">caracteres. El máximo recomendado es de 160 para la mayoría de buscadores.</p>
					</div>
					<div class="form-group">
						<label>Meta Keywords</label>
						<input type="text"  name="meta_keywords" class="form-control">
					</div>
					<div class="form-group">
						<label>Url amigable</label>
						<input type="text"  name="url" class="form-control">
					</div>
				</div>
				<div class="modal-footer">
					<button type="button" class="btn btn-default" data-dismiss="modal">Cancelar</button>
					<button type="submit" class="btn btn-primary">Guardar</button>
				</div>
			</div>
		</div>
	</div>
</form>
<script>
	var normalize = (function() {
		var from = "ÃÀÁÄÂÈÉËÊÌÍÏÎÒÓÖÔÙÚÜÛãàáäâèéëêìíïîòóöôùúüûÑñÇç",
			to   = "AAAAAEEEEIIIIOOOOUUUUaaaaaeeeeiiiioooouuuunncc",
			mapping = {};

		for(var i = 0, j = from.length; i < j; i++ )
			mapping[ from.charAt( i ) ] = to.charAt( i );

		return function( str ) {
			var ret = [];
			for( var i = 0, j = str.length; i < j; i++ ) {
				var c = str.charAt( i );
				if( mapping.hasOwnProperty( str.charAt( i ) ) )
					ret.push( mapping[ c ] );
				else
					ret.push( c );
			}
			return ret.join( '' ).replace( /[^-A-Za-z0-9]+/g, '-' ).toLowerCase();
		}

	})();


</script>
