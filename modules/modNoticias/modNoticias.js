var $jstree={
	init: function(id_cat_web){
		$('#jstree')
		// listen for event
			.on('changed.jstree', function (e, data) {
			var i, j, r = [];
			for(i = 0, j = data.selected.length; i < j; i++) {
				r.push(data.instance.get_node(data.selected[i]).text);
			}
			if(data.node)
				$('#id_cat').val(data.node.data);

		})
		// create the instance
			.jstree({

			"core" : {
				// so that create works
				"check_callback" :function (op) {
					if(op === 'delete_node') { return confirm('¡¡ ATENCIÓN !! Si borra esta categoria, se borrarán todas las subcategorias asociadas. Los productos asociados a esta categoria y/o subcategorias quedarían igualmente sin asignar'); }
				},
				'data' : {
					'url' : 'controllers/AjaxController.php?accion=get-categorias&id_categoria='+$('input#id_cat').val(),
					'data' : function (node) {

						return { 'id' : node.id };
					}
				}
			},

			"plugins" : [ "html_data", "json_data"]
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
				url:"controllers/AjaxController.php?accion=crear-noticias-cat",
				data:data,
				success: function(msg){
					$('#id_cat').val(msg);
					node.data = msg;
					$(node).data('id', msg);
				}
			});

		});

	}
}



$(document).ready(function() {
	$(document).on("click", ".confirmar", function() {
		if(confirm('Pulse aceptar para borrar'))
			$(this).parent().remove();
	});

}); // fin document.ready

