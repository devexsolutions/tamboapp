<style>
#metodos-envio span, .opc-pedido a {
    display: inline-block;
    text-transform: uppercase;
    margin-left: 20px;
    color: #fff!important;
    background: #1c1c1b;
    padding: 17px 40px;
    font-size: 17px;
}
#metodos-envio span.active, .opc-pedido a.active, #metodos-envio span:hover, .opc-pedido a:hover {
    background: #84de21;
}
#metodos-envio span:hover, .opc-pedido a:hover {
    cursor: pointer;
}
</style>
<div class="row">
    <div class="col-md-12">
        <h3>Configurar franjas</h3>
        <p>Aquí podrá establecer las configuraciones generales de las franjas de envío. Para configurarlos, deberá seleccionar tanto la hora de inicio, como la hora de fin, además del nº de pedidos máximo que se aceptarán en esa franja horaria.</p>
    </div>
</div>

<div class="row">
	<div class="col-md-6 col-sm-12">
		<div id="metodos-envio">
			<span data-tipo="envio" class="active">A domicilio</span>
			<span data-tipo="recogida">Recogida en tienda</span>
		</div>
	</div>
</div>
<div class="row">
    <div class="col-md-6 col-sm-12">
        <table class="table clearfix" id="franja-envios"></table>
	</div>
</div>
<hr>
<div class="row">
    <?php if($objeto->controller->franjas){ ?>
    <div class="col-md-6">
        <h3>Franjas diarias <small>(se repetirán de lunes a viernes)</small></h3>
        <table class="table table-striped table-hover ">
            <thead>
                <tr>
                    <th>Hora Inicio</th>
                    <th>Hora Fin</th>
                    <th>Tipo</th>
                    <th>Nº de pedidos máximo</th>
                    <th>Acciones</th>
                </tr>
                <form class="form-inline" role="form" name="franjas" action="<?=$_SERVER['REQUEST_URI']?>&accion=add-franja" method="post">
                    <tr>
                        <th>
                            <select class="form-control" name="inicio" id="inicio-franjas">
                                <?php for($i=0; $i<=24; $i++) {?>
                                <option value="<?=$i?>">
                                    <?=$i?>
                                </option>
                                <?php } ?>
                            </select>
                        </th>
                        <th>
                            <select class="form-control" name="fin" id="fin-franjas">
                                <?php for($i=0; $i<=24; $i++) {?>
                                <option value="<?=$i?>">
                                    <?=$i?>
                                </option>
                                <?php } ?>
                            </select>
                        </th>
                        <th>
                            <select class="form-control" name="tipo" id="tipo-franja">
                                <option value="envio">A domicilio</option>
                                <option value="recogida">Recogida</option>
                            </select>
                        </th>
                        <th>
                            <input type="number" class="form-control" name="num_pedidos" placeholder="Nº Pedidos" id="num-pedidos-franjas">
                        </th>
                        <th>
                            <button type="submit" class="btn btn-default" id="button-franjas">Añadir</button>
                        </th>
                    </tr>
                </form>
            </thead>
            <tbody>
                <?php foreach($objeto->controller->franjas as $franja){ ?>
                <tr>
                    <td><?=$franja->inicio?></td>
                    <td><?=$franja->fin?></td>
                    <td><?=($franja->tipo == 'envio') ? 'A domicilio': 'Recogida en tienda'?></td>
                    <td><?=$franja->num_pedidos?></td>

                    <td class="acciones">
                        <a href="#" class="editar-franja" data-id="<?=$franja->id?>" title="Editar"><i class="fa fa-edit fa-2x"></i></a>
                        <a class="hidden" href="index.php?seccion=Admin&subseccion=envios&accion=eliminarFranja&id=<?=$franja->id?>" title="Eliminar" class="confirmar"><i class="fa fa-trash-o fa-2x"></i></a>
                    </td>
                </tr>
                <?php }?>
            </tbody>
        </table>
    </div>
    <?php } //fin franjas diaras?>
    
    <div class="col-md-6">
        <h3>Franjas especiales <small>(no se podrán hacer pedidos los días y horas marcados)</small></h3>
        <table class="table table-striped table-hover ">
            <thead>
                <tr>
                    <th>Hora Inicio</th>
                    <th>Hora Fin</th>
					<th>Tipo</th>
                    <th>Fecha</th>
                    <th>Acciones</th>
                </tr>
                <form class="form-inline" role="form" name="franjas-especiales" action="<?=$_SERVER['REQUEST_URI']?>&accion=add-franja" method="post">
                    <tr>
                        <th>
                            <select class="form-control" name="inicio" id="inicio-franjas-especiales">
                                <?php for($i=0; $i<=24; $i++) {?>
                                <option value="<?=$i?>">
                                    <?=$i?>
                                </option>
                                <?php } ?>
                            </select>
                        </th>
                        <th>
                            <select class="form-control" name="fin" id="fin-franjas-especiales">
                                <?php for($i=0; $i<=24; $i++) {?>
                                <option value="<?=$i?>">
                                    <?=$i?>
                                </option>
                                <?php } ?>
                            </select>
                        </th>
                        <th>
                            <select class="form-control" name="tipo" id="tipo-franja-especial">
                                <option value="envio">A domicilio</option>
                                <option value="recogida">Recogida</option>
                            </select>
                        </th>
                        <th>
                            <input type="text" class="form-control datepicker" name="fecha" placeholder="dd-mm-yyyy">
                        </th>
                        <th>
                            <button type="submit" class="btn btn-default" id="button-franjas-especiales">Añadir</button>
                        </th>
                    </tr>
                </form>
            </thead>
            <tbody>
            	<?php if($objeto->controller->franjas_especiales){ ?>
                <?php foreach($objeto->controller->franjas_especiales as $franja){ ?>
                <tr>
                    <td>
                        <?=$franja->inicio?></td>
                    <td>
                        <?=$franja->fin?></td>
	                <td><?=($franja->tipo == 'envio') ? 'A domicilio': 'Recogida en tienda'?></td>
                    <td>
                        <?=date( "d-m-Y", strtotime($franja->fecha))?></td>
                    <td>
                        <a href="#" class="editar-franja-especial" data-id="<?=$franja->id?>" title="Editar"><i class="fa fa-edit fa-2x"></i></a>
                        <a href="index.php?seccion=Admin&subseccion=envios&accion=eliminar-franja-especial&id=<?=$franja->id?>" title="Eliminar" class="confirmar"><i class="fa fa-trash-o fa-2x"></i></a>
                    </td>
                </tr>
                <?php }?>
                <?php } //fin franjas especiales?>
            </tbody>
        </table>
    </div>
    
    <hr>
    <div class="col-md-12">
    	<h3>Festivos<br><small>Aquí podrá definir los días diarios festivos del calendario que se repetirán cada año.</small></h3>
        <div class="col-md-3">
        	<form class="form-inline" role="form" name="festivos" action="<?=$_SERVER['REQUEST_URI']?>&accion=add-festivo" method="post">
            	<label for="dia">Dia:</label>
                <select name="dia" class="form-control">
                	<?php for($i=1;$i<=31;$i++){ ?>
                    	<option value="<?=$i?>"><?=$i?></option>
                    <?php }?>
                </select>
                <label for="dia">Mes:</label>
                <select name="mes" class="form-control">
                	<?php for($i=1;$i<=12;$i++){ ?>
                    	<option value="<?=$i?>"><?=$i?></option>
                    <?php }?>
                </select>
                <button type="submit" class="btn btn-default">Añadir</button>
            </form>
        </div>
        <div class="col-md-3">
        <table class="table table-striped table-hover ">
            <thead>
                <tr>
                    <th>Fecha</th>
                    <th>Acciones</th>
                </tr>
            </thead>
            <tbody>
            <?php foreach($objeto->controller->festivos as $festivo){ ?>
            	<tr>
                	<td><?=$festivo->fecha?></td>
                    <td>
                        <a href="#" class="editar-festivo" data-id="<?=$festivo->id?>" title="Editar"><i class="fa fa-edit fa-2x"></i></a>
                        <a href="index.php?seccion=Admin&subseccion=envios&accion=eliminar-festivos&id=<?=$festivo->id?>" title="Eliminar" class="confirmar"><i class="fa fa-trash-o fa-2x"></i></a>
                    </td>
                </tr>
            <?php }?>
            </tbody>
        </table>
        
        </div>
        <div class="col-md-6">
       	                <h3> Liberar un día para que entren más pedidos. <br> <small><strong>Actualizarás</strong> para que TODOS los <strong> pedidos de estado 2 - SERVIDOS a  estado 7 - SERVIDO NO CONTAR </strong>y puedan entrar nuevos pedidos en el día indicado. Pasando al estado 7 las franjas no lo contarán y se podrá hacer nuevos pedidos.</small></h3>
       	                <br>
       	                <?php if($_GET["resultado"]=="ok"){ echo "<h1> OK, día y franjas liberadas. </h1>"; } ?>
        	                <form class="form-inline" role="form" action="<?=$_SERVER['REQUEST_URI']?>&accion=cambiarEstados-fecha" method="post">
                            <select class="form-control" name="tipo" >
                                <option value="envio">A domicilio</option>
                                <option value="recogida">Recogida</option>
                            </select>
                            <input type="text" class="form-control datepicker" name="fecha" placeholder="dd-mm-yyyy" required>
                            <button type="submit" class="btn btn-default">Desbloquear día y Aceptar Nuevos Pedidos</button>
                			</form>
        </div>
    </div>
</div>

<script type="text/x-tmpl" id="envios-template">
			<thead class="hidden-xs">
				<tr>
					<th widht="15%">Hora</th>
				{% for (var i=0, dia; dia=o.dias[i]; i++) { %}
					<th width="15%">{%=dia.texto%}</th>
				{% } %}
    </tr>
    </thead>
			<tbody class="visible-xs">
				{% for (var i=0, dia; dia=o.dias[i]; i++) { %}
				<tr>
					<td class="dia-movil">{%=dia.texto%}</td>
					{% for (var j=0, franja; franja=o.franjas[j]; j++) { %}
					<td>
						<span class="visible-xs"></span>{%=franja.texto%}
						{% if(franja.disponible[i] == 1){ %}

							<div class="alert alert-block alert-success" data-franja="{%=franja.id%}" data-dia="{%=o.dias[i].fecha%}">
								 <strong><i class="fa fa-check"></i></strong> {%=franja.ocupacion[j]%}
    </div>

							{% }else if(franja.disponible[i] ==2){ %}
							<div class="alert alert-block alert-info escoger-franja" data-franja="{%=franja.id%}" data-dia="{%=o.dias[i].fecha%}">
								 <strong><i class="fa fa-check" aria-hidden="true"></i></strong> {%=franja.ocupacion[j]%}
    </div>
							{% }else { %}
							<div class="alert alert-block alert-danger" data-franja="{%=franja.id%}" data-dia="{%=o.dias[i].fecha%}">
								 <strong><i class="fa fa-times"></i></strong> {%=franja.ocupacion[j]%}
    </div>
							{% } %}
    </td>
					{% } %}
    </tr>
				{% } %}

    </tbody>
			<tbody class="hidden-xs">
				{% for (var i=0, franja; franja=o.franjas[i]; i++) { %}
					<tr>
						<td><span class="hidden-xs">de </span>{%=franja.texto%}</td>
						{% for (var j=0, disponible; disponible=o.franjas[i].disponible[j]; j++) { %}

						<td>
							<span class="hidden-xs">{%=o.dias[j].texto%}</span>
							{% if(disponible == 1){ %}

							<div class="alert alert-block alert-success" data-franja="{%=franja.id%}" data-dia="{%=o.dias[j].fecha%}">
								 <strong><i class="fa fa-check"></i></strong> {%=franja.ocupacion[j]%}
    </div>

							{% }else if(disponible ==2){ %}
							<div class="alert alert-block alert-info escoger-franja" data-franja="{%=franja.id%}" data-dia="{%=o.dias[j].fecha%}">
								 <strong><i class="fa fa-check" aria-hidden="true"></i></strong> {%=franja.ocupacion[j]%}
    </div>
							{% }else { %}
							<div class="alert alert-block alert-danger" data-franja="{%=franja.id%}" data-dia="{%=o.dias[j].fecha%}">
								 <strong><i class="fa fa-times"></i></strong> {%=franja.ocupacion[j]%}
    </div>
							{% } %}

    </td>
						{% } %}
    </tr>

				{% } %}
    </tbody>
     
</script>

<script src="../web/tambo/js/cesta.js?v=<?php echo time(); ?>"></script>


<script>
    $(document).ready(function (e) {

        $('.editar-franja').click(function (e) {
			e.preventDefault();
			var id = $(this).data('id');
            $.ajax({
				type:"POST",
				url:"controllers/AjaxController.php?accion=get-franja",
				data:"id="+id,
				 success: function(msg){
                    $('#inicio-franjas').val(msg.inicio);
                    $('#fin-franjas').val(msg.fin);
                    $('#num-pedidos-franjas').val(msg.num_pedidos);
                    $('#tipo-franja').val(msg.tipo);
                    $('#button-franjas').html('').html('Editar');
                    $('form[name=franjas]').attr('action', '<?=$_SERVER['REQUEST_URI']?>&accion=editar-franja&id='+id);
				}
			});
        });
		
		$('.editar-franja-especial').click(function (e) {
			e.preventDefault();
			var id = $(this).data('id');
            $.ajax({
				type:"POST",
				url:"controllers/AjaxController.php?accion=get-franja&especial=true",
				data:"id="+id,
				success: function(msg){
                    $('#inicio-franjas-especiales').val(msg.inicio);
                    $('#fin-franjas-especiales').val(msg.fin);
                    $('input[name=fecha]').val(msg.fecha);
                    $('#tipo-franja-especial').val(msg.tipo);
                    $('#button-franjas-especiales').html('').html('Editar');
                    $('form[name=franjas-especiales]').attr('action', '<?=$_SERVER['REQUEST_URI']?>&accion=editar-franja&id='+id);
				}
			});
        });
		Cesta.getEnvios('envio');
    });
	
    $(document).on('click','#metodos-envio span',function(){
        $('#metodos-envio span').each(function(){
            if($(this).hasClass('active'))
                $(this).removeClass('active');
        })
        $(this).addClass('active');
        Cesta.getEnvios($(this).data('tipo'));
    })
</script>