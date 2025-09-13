// botones de utilidades

$('.actualizar-catalogo').on('click',function(){
	
	$.ajax({
		type:"GET",
		url:"cron.php?token=4WZ0674XH9mg0XD3EbyyTEalZjMJGvZw&accion=sincronizar-db&manual",
		beforeSend: function(){
			$('#progreso').removeClass('hidden');
			$('#resultado').html('');
			$('#resultado-col').removeClass('hidden');
		},
		success: function(msg){
			$('#progreso').addClass('hidden');
			$('#resultado').html(msg)
		}
	});
	
});

$('.eliminar-productos').on('click',function(){
	
	$.ajax({
		type:"GET",
		url:"cron.php?token=4WZ0674XH9mg0XD3EbyyTEalZjMJGvZw&accion=eliminar-productos",
		beforeSend: function(){
			$('#progreso').removeClass('hidden');
			$('#resultado').html('');
			$('#resultado-col').removeClass('hidden');
		},
		success: function(msg){
			$('#progreso').addClass('hidden');
			$('#resultado').html(msg)
		}
	});
	
});

$('.productos-sin-familias').on('click',function(){
	
	$.ajax({
		type:"GET",
		url:"controllers/AjaxController.php?accion=productos-sin-familias",
		beforeSend: function(){
			$('#progreso').removeClass('hidden');
			$('#resultado').html('');
			$('#resultado-col').removeClass('hidden');
		},
		success: function(msg){
			$('#progreso').addClass('hidden');
			if(msg){
				html = '<pre><strong>Total productos: </strong>'+msg.length+'<br><hr>';
				$.each(msg, function(index, element){
					html+='<strong>REFERENCIA: </strong>'+element.referencia+' <strong>PRODUCTO: </strong>'+element.texto_web+'. <strong>FAMILIA TAMBO: </strong>'+element.familia+'. <strong>CATEGORÍA WEB: </strong>'+element.categoria+'<br>';
				});
			}else{
				html = 'No se han encontrado productos para la búsqueda';	
			}
			$('#resultado').html(html)
		}
	});
	
});

$('.productos-sin-categoria').on('click',function(){
	$.ajax({
		type:"GET",
		url:"controllers/AjaxController.php?accion=productos-sin-categoria",
		beforeSend: function(){
			$('#progreso').removeClass('hidden');
			$('#resultado').html('');
			$('#resultado-col').removeClass('hidden');
		},
		success: function(msg){
			$('#progreso').addClass('hidden');
			if(msg){
				html = '<pre><strong>Total productos: </strong>'+msg.length+'<br><hr>';
				$.each(msg, function(index, element){
					html+='<strong>REFERENCIA: </strong>'+element.referencia+' <strong>PRODUCTO: </strong>'+element.texto_web+'. <strong>FAMILIA TAMBO: </strong>'+element.familia+'. <strong>ACTIVO: </strong>'+element.estado+'<br>';
				});
			}else{
				html = 'No se han encontrado productos para la búsqueda';	
			}
			$('#resultado').html(html)
		}
	});
});

$('.productos-sin-imagenes').on('click',function(){
	
	$.ajax({
		type:"GET",
		url:"controllers/AjaxController.php?accion=productos-sin-imagenes",
		beforeSend: function(){
			$('#progreso').removeClass('hidden');
			$('#resultado').html('');
			$('#resultado-col').removeClass('hidden');
		},
		success: function(msg){
			$('#progreso').addClass('hidden');
			if(msg){
				html = '<pre><strong>Total productos: </strong>'+msg.length+'<br><hr>';
				$.each(msg, function(index, element){
					html+='<strong>REFERENCIA: </strong>'+element.referencia+' <strong>PRODUCTO: </strong>'+element.texto_web+'. <strong>FAMILIA TAMBO: </strong>'+element.familia+'. <strong>CATEGORÍA WEB: </strong>'+element.categoria+'<br>';
				});
			}else{
				html = 'No se han encontrado productos para la búsqueda';	
			}
			$('#resultado').html(html)
		}
	});
	
});