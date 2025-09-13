$(document).ready(function() {

	$('button.submit').click(function(e) {
        e.preventDefault();
		var form = $('form[name='+$(this).data('submit')+']');
		form.submit();
		return true;
    });
	
	$('.editar-permisos').click(function(e) {
		e.preventDefault();
        var id_perfil = $(this).data('id');
		var title = $(this).data('perfil');
		$.ajax({
			type:"POST",
			async:true,
			url:"controllers/AjaxController.php?accion=get-permisos",
			data: "id_perfil="+id_perfil,
			async:true,
			success: function(msg){
				
				$('#permisosLabel').html('').html('Editar permisos de '+title);
				$('input[name=perfil]').val(id_perfil);
				
				obj = JSON.parse(msg);
				
				$.each(obj, function(index, element){
					
					if(element.permisos != null && element.permisos!=0)
						$('input[name='+element.nombre+'][value=1]').attr('checked', 'checked');
					else
						$('input[name='+element.nombre+'][value=0]').attr('checked', 'checked');
					
				});
			}
			
		});
		
		return true;
    });
	
	//botón de guardar permisos
	$('#editar-permisos').click(function(e) {
        e.preventDefault();
		
		$.ajax({
			type:"POST",
			url:"controllers/AjaxController.php?accion=editar-permisos",
			data:$('form[name=edit-permisos]' ).serializeArray(),
			success: function(msg){
				
				$('.alert').html().html('Modificación realizada correctamente');
				$('.alert').removeClass('hidden');
				setTimeout(function(){
					$('.alert').addClass('hidden')
				}, 6000);
				
				
				
			}
		});
		
    });
	
	//boton de editar perfiles
	$('a.editar-perfil').click(function(e) {
        
		var id_perfil = $(this).data('id');
		$.ajax({
			type:"POST",
			async:true,
			url:"controllers/AjaxController.php?accion=get-perfil",
			data: "id_perfil="+id_perfil,
			async:true,
			success: function(msg){
				
				obj = JSON.parse(msg);
				$('#perfilLabel').html('').html('Editar perfil de '+obj.nombre);
				$('form[name=perfiles]').find('input[name=id_perfil]').val(id_perfil);
				$('form[name=perfiles]').find('input[name=nombre]').val(obj.nombre);
				$('form[name=perfiles]').find('textarea[name=descripcion]').val(obj.descripcion);
				$('form[name=perfiles]').attr('action', 'index.php?seccion=Empleados&accion=editar-perfil');
				$('button[data-submit=perfiles]').html('').html('Editar');
			}
			
		});
		
    });
	
	//botón de editar empleados
	
	$('a.editar-empleado').click(function(e) {
        
		var id_empleado = $(this).data('id');
		$.ajax({
			type:"POST",
			async:true,
			url:"controllers/AjaxController.php?accion=get-empleado",
			data: "id_empleado="+id_empleado,
			async:true,
			success: function(msg){
				
				obj = JSON.parse(msg);
				$('#perfilLabel').html('').html('Editar empleado'+obj.nombre);
				$('form[name=empleados]').find('input[name=id_empleado]').val(id_empleado);
				$('form[name=empleados]').find('input[name=nombre]').val(obj.nombre);
				$('form[name=empleados]').find('input[name=email]').val(obj.email);
				$('form[name=empleados]').find('select[name=id_perfil]').val(obj.id_perfil);
				$('form[name=empleados]').attr('action', 'index.php?seccion=Empleados&accion=editar-empleado');
				$('button[data-submit=empleados]').html('').html('Editar');
			}
			
		});
		
    });
	

}); // fin document.ready


