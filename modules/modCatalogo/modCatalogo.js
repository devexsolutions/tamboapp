var $jstree={
	init: function(id_cat_web, extensiones){
		$('#jstree')
		// listen for event
			.on('changed.jstree', function (e, data) {
			var i, j, r = [];
			for(i = 0, j = data.selected.length; i < j; i++) {
				r.push(data.instance.get_node(data.selected[i]).text);
			}
			if(data.node)
				$('#save-cat').data('id-cat-web', data.node.data);

		})
		// create the instance
			.jstree({

			"core" : {
				// so that create works
				"check_callback" :function (op) {
					if(op === 'delete_node') { return confirm('¡¡ ATENCIÓN !! Si borra esta categoria, se borrarán todas las subcategorias asociadas. Los productos asociados a esta categoria y/o subcategorias quedarían igualmente sin asignar'); }
				},
				'data' : {
					'url' : 'controllers/AjaxController.php?accion=get-categorias&id_categoria='+id_cat_web,
					'data' : function (node) {

						return { 'id' : node.id };
					}
				}
			},

			"plugins" : extensiones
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
					$('#save-cat').data('id-cat-web', msg);
					node.data = msg;
					$(node).data('id', msg);
				}
			});

		}).bind("move_node.jstree", function (e, data) {
			$('#save-cat').data('id-tambo', data.node.data);
			$parent = $('#jstree').jstree(true).get_node(data.parent);
			$('#save-cat').data('id-cat-web',$parent.data);
			var data = "id-tambo="+data.node.data+"&id-cat-web="+$parent.data;
			$.ajax({
				type:"POST",
				url:"controllers/AjaxController.php?accion=mover-arbol",
				data:data,
				success: function(msg){
					//
				}
			});
		});

	}
}


var Categorias = (function(){

	var init= function(){
		displayModal();
	},
		displayModal = function(){

			$('.tooltip-enlace').click(function(e) {

				$('#jstree').jstree('destroy');
				$jstree.init($(this).data('id-cat-web'),["contextmenu","html_data", "json_data"]);
				$('#save-cat').data('id-tambo',$(this).data('id-tambo'));
				$modal = $('#categoriasAjax');
				$modal.find('h4').html('Asociar Categoria');
				$modal.find('.modal-footer').removeClass('hidden');
			});

			$('.ordenar-categorias').click(function(e) {

				$('#jstree').jstree('destroy');
				$jstree.init($(this).data('id-cat-web'),["contextmenu",'dnd',"html_data", "json_data"]);
				$modal = $('#categoriasAjax');
				$modal.find('h4').html('Ordenar Categorias');
				$modal.find('.modal-footer').addClass('hidden');
			});

			$('.seleccionar-categoria').click(function(e) {

				$('#jstree').jstree('destroy');
				$jstree.init($(this).data('id-cat-web'),["html_data", "json_data"]);
				$modal = $('#categoriasAjax');
			});
		},
		guardar = function(id_tambo, id_cat_web){
			/*var v =$("#jstree").jstree(true).get_json('#', { 'flat': true });
				console.log(v);
				var n = $("#jstree").jstree("get_selected").attr("data");
				console.log(n);*/


			var data = "id-tambo="+id_tambo+"&id-cat-web="+id_cat_web;

			$.ajax({
				type:"POST",
				url:"controllers/AjaxController.php?accion=asociar-cat",
				data:data,
				success: function(msg){
					window.location.reload(true);
				}
			});
		};
	return{

		init: init,
		guardar: guardar

	}
})();

$(document).on('click', 'input[name=destacado]', function(){
	id_producto = $(this).data('id-producto');
	if($(this).is(':checked'))
		destacar = 0;
	else
		destacar = 1;
	$.ajax({
		type:"POST",
		url:"controllers/AjaxController.php?accion=destacar-producto",
		data: "id_producto="+id_producto+"&destacado="+destacar
	})
});

$(document).on('change', '.sel-prioridad', function() {
	var self = $(this);
	$.ajax({
		type:"POST",
		url:"controllers/AjaxController.php?accion=set-prioridad",
		data: "id_producto="+self.data('id-producto')+"&prioridad="+self.val(),
		success: function(){
			alert("Modificación realizada correctamente.");
		}
	})
});
