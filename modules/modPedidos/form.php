<?php $pedido= $objeto->controller->pedido ?>
<div>
    <a href="index.php?seccion=Pedidos&subseccion=imprimirPedido&id_pedido=<?=$pedido->id_pedido?>" class="btn btn-info" target="_blank"><i class="fa fa-print"></i> Imprimir</a>
</div>
<h2>Información del pedido</h2>
<input disabled type="hidden" name="id_pedido" id="id_pedido" value="<?=$pedido->id_pedido?>">
<div class="row">
    <div class="col-md-9">
        <div class="form-group col-md-4">
            <label for="nombre">Fecha:</label>
            <input disabled type="text" name="nombre" id="nombre" class="form-control" value="<?=date("d-m-Y", strtotime($pedido->fecha_pedido))?>">
        </div>
        <div class="form-group col-md-4">
            <label for="apellidos">Cliente:</label>
            <input disabled type="text" name="apellidos" id="apellidos" class="form-control" value="<?=$pedido->cliente->nombre." ".$pedido->cliente->apellidos?>">
        </div>

        <div class="form-group col-md-4">
            <label for="email">Franja de entrega:</label>
            <input disabled type="email" name="email" id="email" class="form-control" value="De <?=$pedido->franja->inicio?>:00 a <?=$pedido->franja->fin?>:00 el <?=date("d-m-Y", strtotime($pedido->fecha_entrega))?>">
        </div>
        <div class="col-md-12">
            <h3>Productos del pedido</h3>
            <table class="table table-hover table-bordered table-striped" id="listado-productos">
                <thead>
                    <tr>
                        <th colspan="6" align="center">Referencia del pedido: <?=$_GET['id']?> <span class="pull-right"><strong>ENTREGA: </strong>De <?=$pedido->franja->inicio?>:00 a <?=$pedido->franja->fin?>:00 el <?=date("d-m-Y", strtotime($pedido->fecha_entrega))?></span><br>Cliente: <?=$pedido->cliente->nombre." ".$pedido->cliente->apellidos?> </th>
                    </tr>
                    <tr>
                        <th>Ref.</th>
                        <th>Nombre</th>
                        <th>Unidades</th>
                        <th>Precio / Unidad </th>
                        <th>Subtotal</th>
                        <th>En caso de falta</th>
                    </tr>
                </thead>
                <tbody>
                    <?php $subtotal = 0; $iva = 0?>
                    <?php foreach($pedido->productos as $producto){ ?>
                    <tr>
                        <td>
                            <?php if($producto->sustituto){ ?>
                            <div style="text-decoration:line-through"><?=$producto->referencia?></div>
                            <div><strong>Sustituido por:</strong> <?=$producto->sustituto->referencia?></div>
                            <?php }elseif($producto->devuelto){?>
                            <div style="text-decoration:line-through"><?=$producto->referencia?></div>
                            <div><strong>NO SERVIDO</strong></div>
                            <?php }else{ ?>
                            <?=$producto->referencia?>
                            <?php }?>
                        </td>
                        <td>
                            <?php if($producto->sustituto){ ?>
                            <div style="text-decoration:line-through"><?=$producto->detalles?></div>
                            <div><strong>Sustituido por:</strong> <?=$producto->sustituto->nombre?></div>
                            <?php }elseif($producto->devuelto){?>
                            <div style="text-decoration:line-through"><?=$producto->detalles?></div>
                            <div><strong>NO SERVIDO</strong></div>
                            <?php }else{ ?>
                            <?=$producto->detalles?>
                            <?php }?>
                        </td>
                        <td>
                            <?php if($producto->sustituto){ ?>
                            <span style="text-decoration: line-through"><?= ($producto->precio_venta ? $producto->cantidad : number_format($producto->cantidad,0)) ?></span><br>
                            <span><?= ($producto->sustituto->precio_venta ? $producto->sustituto->cantidad . ' Kg' : number_format($producto->sustituto->cantidad,0)) ?></span>
                            <?php } else { ?>
                            <?= ($producto->venta_peso ? $producto->cantidad . ' Kg' :  number_format($producto->cantidad,0)) ?>
                            <?php }?>
                        </td>
                        <td>
                            <?php if($producto->sustituto){ ?>
                            <div style="text-decoration:line-through"><?=$producto->precio_unidad?>&euro;</div>
                            <div><?=$producto->sustituto->precio?>&euro;</div>
                            <?php }elseif($producto->devuelto){?>
                            <div style="text-decoration:line-through"><?=$producto->precio_unidad?>&euro;</div>
                            <?php }else{ ?>
                            <?=$producto->precio_unidad?>&euro;
                            <?php }?>

                        </td>
                        <td>
                            <?php if($producto->sustituto){ $subtotal+=$producto->sustituto->subtotal; ?>
                            <div style="text-decoration:line-through"><?=number_format($producto->subtotal,2)?>&euro;</div>
                            <div><?=$producto->sustituto->subtotal?>&euro;</div>
                            <?php }elseif($producto->devuelto){  $subtotal-=$producto->subtotal; ?>
                            <div style="text-decoration:line-through"><?=number_format($producto->subtotal,2)?>&euro;</div>
                            <?php }else{ ?>
                            <?=number_format($producto->subtotal,2)?>&euro;
                            <?php }?>
                        </td>
                        <td><? if($producto->accion_compra == _SUSTITUIR_) echo 'Sustituir'; else if($producto->accion_compra == 2){ ?><a href="index.php?seccion=Pedidos&accion=eliminarProducto&id=<?=$_GET['id']?>&id_producto=<?=$producto->id_producto?>" class="confirmar btn btn-danger">Eliminar</a> <?php }else echo 'No servir'?></td>
                    </tr>
                    <?php } ?>
                </tbody>
                <tfoot>
                    <tr><td colspan="5" align="right">Subtotal</td><td><?=number_format($pedido->subtotal,2)?>&euro;</td></tr>
                    <tr><td colspan="5" align="right">Gastos de envío</td><td><?=$pedido->portes?>&euro;</td></tr>
                    <?php if($pedido->reembolso){ ?>
                    <tr><td colspan="5" align="right">Diferencia producto sustituido</td><td><?=number_format($pedido->reembolso * -1,2)?>&euro;</td></tr>
                    <tr><td colspan="5" align="right">Total sin reembolso</td><td><?=number_format($pedido->total,2)?>&euro;</td></tr>
                    <tr><td colspan="5" align="right">Total a pagar</td><td><?=number_format($pedido->total-$pedido->reembolso,2)?>&euro;</td></tr>
                    <?php }else{ ?>
                    <tr><td colspan="5" align="right">Total</td><td><?=number_format($pedido->total,2)?>&euro;</td></tr>
                    <?php }?>
                </tfoot>
            </table>
			
			<?php 
				if ($productos_posteriores = $objeto->controller->productos_posteriores) { 
					$total = 0;
				?>
				<hr>
				<h5>Productos añadidos</h5>
				<table class="table table-hover table-bordered table-striped">
					<thead>
						<tr>
							<th>Ref.</th>
							<th>Nombre</th>
							<th>Unidades</th>
							<th>Precio / Unidad </th>
							<th>Subtotal</th>
						</tr>
					</thead>
					<tbody>
					<?php 
					foreach ($productos_posteriores as $item) { 
						$total += $item->subtotal;
					?> 
						<tr>
							<td><?php echo $item->referencia; ?></td>
							<td><?php echo $item->detalles; ?></td>
							<td><?php echo $item->cantidad; ?></td>
							<td><?php echo number_format($item->precio_unidad, 2); ?>&euro;</td>
							<td><?php echo number_format($item->subtotal, 2); ?>&euro;</td>
						</tr>
					<?php }
						$total = number_format($total, 2);
					?>
					</tbody>
					<tfoot>
						<tr><td colspan="4" align="right">Total</td><td><?php echo $total; ?>&euro;</td></tr>
					</tfoot>
				</table>
				<h5><b>Añadidos <?php echo count($productos_posteriores) ?> productos por un total de <?php echo $total; ?>&euro;</b></h5>
				<?php
				}
			if($pedido->id_estado != _PEDIDO_SERVIDO_){ ?>
            <hr><h5>Añadir producto al pedido</h5>
            <form action="index.php?seccion=Pedidos&accion=addProductoPedido&id_pedido=<?=$_GET['id']?>" method="post">
                <div class="row">
                    <div class="col-md-6 form-group" id="form-addPedidos">
                        <input type="hidden" name="id_producto">
                        <label>Producto</label>
                        <input type="text" class="form-control" id="buscar-productos" required>
                    </div>
                    <div class="col-md-6 form-group">
                        <label>Cantidad</label>
                        <input type="text" name="cantidad" class="form-control" required>
                    </div>
                    <div class="col-md-12"><button type="submit" class="btn btn-success">Añadir al pedido</button></div>
                </div>
            </form>
            <?php } ?>
            <?php if($pedido->id_estado != _PEDIDO_SERVIDO_ && $objeto->login->id_empleado == '7'){ ?>
            <a data-toggle="modal" data-target="#modalCambiarPortes">Cambiar gastos de envío</a>
            <?php }?>

        </div>
    </div>
    <div class="col-md-3">
        <?php if($pedido->tipo == 'recogida') { ?>
           <div class="alert alert-danger">Este pedido está marcado para recogida en tienda</div>
           <?php }else { ?>
           <div class="alert alert-danger">Este pedido está marcado para envío a domicilio</div>
           <?php } ?>
        <h4>Dirección de entrega</h4>
        <div class="pull-right">
            <a href="index.php?seccion=Pedidos&subseccion=imprimirDireccionPedido&id_pedido=<?=$pedido->id_pedido?>" class="btn btn-info" target="_blank"><i class="fa fa-print"></i> Imprimir</a>
            <a href="index.php?seccion=Pedidos&subseccion=imprimirDireccionPedido&id_pedido=<?=$pedido->id_pedido?>&conFactura=si" class="btn btn-info" target="_blank"><i class="fa fa-print"></i> Imprimir con Factura</a>
		</div>
        <div class="jumbotron">
            <div id="direccion-entrega">
                <strong>Referencia Pedido: <?=$_GET['id']?></strong><br>
                <?=$pedido->direccion?>
            </div>
			<a class="btn btn-block btn-info" data-toggle="modal" data-target="#modalCambiarDireccion"><i class="fa fa-pencil"></i> Modificar dirección</a>
            <a class="btn btn-block btn-warning" href="index.php?seccion=Clientes&subseccion=form&id=<?=$pedido->id_cliente?>">Ver ficha del cliente</a>

        </div>
        <hr>
        <?php if($pedido->observaciones){ ?>
        <h4>Observaciones del cliente</h4>
        <div class="jumbotron">
            <?=$pedido->observaciones?>
        </div>
        <hr>
        <?php }?>
        <h4>Historial</h4>
        <div class="jumbotron">
            <span><strong>Fecha</strong>: <?=date("H:i:s \d\e\l d-m-Y", strtotime($pedido->fecha_pedido))?></span>
            <span><strong>Estado</strong>: <?=$pedido->estado?></span>
            <span><strong>Método de pago</strong>: <?=$pedido->metodo_pago?></span>
            <span>
                <strong>Pagado:</strong>
                <select name="cambia-pago" class="form-control" <?php if($pedido->metodo_pago == 'TARJETA'){ ?> disabled <?php } ?>>
                    <option value="0" <?php if(!$pedido->pagado){ ?> selected <?php }?>>NO</option>
                    <option value="1" <?php if($pedido->pagado){ ?> selected <?php }?>>SÍ</option>
                </select>
                <div class="hidden alert alert-info" id="banner">Se cambió correctamente</div>
            </span>
            <?php if($pedido->envio){ ?>
            <h5>El pedido ha sido procesado</h5>
            <span>Envio gestionado por <strong><em><?=$pedido->envio->empleado?></em></strong> el día <?=date("d \d\e\l m \d\e Y", strtotime($pedido->envio->fecha_procesado))?> a las <?=date("H:i:s", strtotime($pedido->envio->fecha_procesado))?></span>
            <span><a class="btn btn-block btn-warning" href="modules/modEnvios/albaranes/albaran-<?=$_GET['id']?>.pdf" target="_blank">Ver factura</a></span>
            <?php if($objeto->login->id_perfil == 1){ ?>
            <a class="btn btn-danger btn-block pull-left" href="index.php?seccion=Envios&subseccion=form&accion=abrirPedido&id=<?=$_GET['id']?>" id="abrirPedido">Abrir pedido</a>
            <?php } ?>
            <script>
                $(document).ready(function(e) {
                    $('#abrirPedido').on('click', function(e){
                        return confirm(' ¡ Atención ! Esta acción volverá a abrir el pedido para que sea procesado de nuevo. Pulse ACEPTAR para continuar o CANCELAR para anular esta acción')
                    })
                });
            </script>
            <?php }elseif($pedido->id_estado != 3 && $pedido->id_estado != 5){?>
            <span><a class="btn btn-block btn-warning" href="index.php?seccion=Envios&subseccion=form&id=<?=$_GET['id']?>">Procesar Pedido</a></span>
            <?php }?>

        </div>
		
		<h4>Entrega, estado y pago</h4>
		<div class="jumbotron">
			<div class="row">
				<form id="frm_varios" action="controllers/AjaxController.php?accion=actualizar-varios">

						<span>
							<strong>Fecha de entrega:</strong>
						</span>
						<span>
							<input name="fecha_entrega" class="datepicker" value="<?php echo date("d-m-Y", strtotime($pedido->fecha_entrega)); ?>">
						</span>
						<span>
							<strong>Franja horaria:</strong>
							<select class="form-control" name="franja_entrega">
								<?php
								foreach ($objeto->controller->franjas_disponibles as $item) { ?>
								<option value="<?php echo $item->id; ?>" <?php if ($pedido->franja->id == $item->id) { echo 'selected'; }?>><?php echo $item->rango; ?></option>	
								<?php }
								?>
							</select>
						</span>
						<span>
							<strong>Estado:</strong>
							<select class="form-control" name="id_estado">
								<?php
								foreach ($objeto->controller->estados as $item) { ?>
								<option value="<?php echo $item->id_estado; ?>" <?php if ($pedido->id_estado == $item->id_estado) { echo 'selected'; }?>><?php echo $item->nombre; ?></option>	
								<?php }
								?>
							</select>
						</span>
						<span>
							<strong>Método pago:</strong>
							<select class="form-control" name="metodo_pago">
								<option value="TARJETA" <?php if ($pedido->metodo_pago == 'TARJETA') { echo 'selected'; } ?>>Tarjeta</option>
								<option value="tarjeta-domicilio" <?php if ($pedido->metodo_pago == 'tarjeta-domicilio') { echo 'selected'; } ?>>Tarjeta en domicilio</option>
							</select>
						</span>
						<span>
							<button type="submit" class="btn btn-block btn-warning">Guardar cambios</button>
						</span>
						<input type="hidden" name="id_pedido" value="<?php echo $pedido->id_pedido; ?>">
				</form>
			</div>
		</div>
		
        <?php if($pedido->ip){ ?>
        <h4>IP: <?=$pedido->ip?></h4>
        <?php if($pedido->info_ip){ ?>
        <div class="jumbotron">
            <span><strong>Operador:</strong> <?=$pedido->info_ip->isp?></span>
            <span><strong>Nodo:</strong> <?=$pedido->info_ip->as?></span>
            <span><strong>Localidad:</strong> <?=$pedido->info_ip->city?></span>
            <span><strong>Region:</strong> <?=$pedido->info_ip->regionName?></span>
            <span><strong>Pais:</strong> <?=$pedido->info_ip->country?></span>
            <span><strong>Localización del nodo:</strong></span>
            <div id="map-canvas" style="width:100%; height:150px;"></div>
        </div>
        <?php }?>
        <?php }?>
    </div>


</div>

<form name="frm_modificar_direccion" action="controllers/AjaxController.php?accion=modificar-direccion">
    <div class="modal fade" id="modalCambiarDireccion" tabindex="-1" role="dialog" aria-labelledby="myModalLabel">
        <div class="modal-dialog" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>
                    <h4 class="modal-title" id="myModalLabel">Modificar dirección</h4>
                </div>
                <div class="modal-body">
					<div class="row">
						<div class="col-md-4">
							<div class="form-group">
								<label for="inputCompany">Tipo de vía:</label>
									<select name="tipo_via" id="tipo_via" class="form-control">
										<option value="Avenida">Avenida</option>
										<option value="Calle">Calle</option>
										<option value="Callejón">Callejón</option>
										<option value="Camino">Camino</option>
										<option value="Carretera">Carretera</option>
										<option value="Glorieta">Glorieta</option>
										<option value="Pasaje">Pasaje</option>
										<option value="Paseo">Paseo</option>
										<option value="Plaza">Plaza</option>
										<option value="Poligono">Poligono</option>
										<option value="Rambla">Rambla</option>
										<option value="Residencia">Residencia</option>
										<option value="Ronda">Ronda</option>
										<option value="Travesía">Travesía</option>
										<option value="Urbanización">Urbanización</option>
										<option value="Via">Via</option>
									</select>
							</div>
							<!--end form-group-->
						</div>
						<div class="col-md-4">
							<div class="form-group">
								<label for="nombre_via">Nombre de la vía: <span class="text-error">*</span></label>
								<input type="text" name="nombre_via" id="nombre_via" class="form-control" required>
							</div>
							<!--end form-group-->
						</div>
						<div class="col-md-4">
							<div class="form-group">
								<label for="codigo_postal">Código Postal</label>
								<select name="codigo_postal" class="form-control">
									<option value="10001">Cáceres - 10.001</option>
									<option value="10002">Cáceres - 10.002</option>
									<option value="10003">Cáceres - 10.003</option>
									<option value="10004">Cáceres - 10.004</option>
									<option value="10005">Cáceres - 10.005</option>
									<option value="10195">Cáceres - 10.195</option>
								</select>
							</div>
						</div>
					</div>
					<div class="row">
						<div class="col-md-2">
							<div class="form-group">
								<label for="num">Nº: <span class="text-error">*</span></label>
									<input type="text" name="num" id="num" class="form-control" required>
							</div>

							<!--end form-group-->
						</div>
						   <div class="col-md-2">
							<div class="form-group">
								<label for="piso">Piso:</label>
									<input type="text" name="piso" id="piso" class="form-control">
							</div>
							<!--end form-group-->
						</div>
						<div class="col-md-2">
							<div class="form-group">
								<label for="puerta">Puerta:</label>
									<input type="text" name="puerta" id="puerta"  class="form-control">
							</div>
							<!--end form-group-->
						</div>
						<div class="col-md-2">
							<div class="form-group">
								<label for="escalera">Escalera:</label>
									<input type="text" name="escalera" id="escalera" class="form-control">
							</div>
							<!--end form-group-->
						</div>
						<div class="col-md-2">
							<div class="form-group">
								<label for="row bloque">Bloque:</label>
									<input type="text" name="bloque" class="form-control">
							</div>
							<!--end form-group-->
						</div>
					</div>
					<input type="hidden" name="id_pedido" value="<?=$_GET['id']?>">
					<input type="hidden" name="nombre" value="<?=$pedido->cliente->nombre?>">
					<input type="hidden" name="apellidos" value="<?=$pedido->cliente->apellidos?>">
					<input type="hidden" name="telefono" value="<?=$pedido->cliente->telefono?>">
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-default" data-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-primary">Modificar</button>
                </div>
            </div>
        </div>
    </div>
</form>

<!-- Modal -->
<form name="form-portes" method="post" action="index.php?seccion=Pedidos&subseccion=form&accion=modificarPortes&id=<?=$_GET['id']?>">
    <div class="modal fade" id="modalCambiarPortes" tabindex="-1" role="dialog" aria-labelledby="myModalLabel">
        <div class="modal-dialog" role="document">
            <div class="modal-content">
                <div class="modal-header">
                    <button type="button" class="close" data-dismiss="modal" aria-label="Close"><span aria-hidden="true">&times;</span></button>
                    <h4 class="modal-title" id="myModalLabel">Modal title</h4>
                </div>
                <div class="modal-body">
                    <div class="alert alert-danger">ATENCIÓN!!!! <br>Tenga cuidado al cambiar los portes, cambiarán los totales del pedido. Use el separador punto (.) para los decimales.</div>

                    <div class="form-group">
                        <label>Escriba los nuevos portes.</label>
                        <input type="hidden" name="id_pedido" value="<?=$_GET['id']?>">
                        <input type="text" name="portes" class="form-control">
                    </div>

                </div>
                <div class="modal-footer">
                    <button type="button" class="btn btn-default" data-dismiss="modal">Cancelar</button>
                    <button type="submit" class="btn btn-primary">Modificar</button>
                </div>
            </div>
        </div>
    </div>
</form>
<script src="//maps.googleapis.com/maps/api/js?key=AIzaSyAIH49IgAM9F-Jq6e-_HbDnhIZm3y7wZis&sensor=false&libraries=places"></script>
<script>
    var myLatlng = new google.maps.LatLng(<?=$pedido->info_ip->lat?>, <?=$pedido->info_ip->lon?>);
    var mapOptions = {
        center: myLatlng,
        zoom: 14
    };
    var map = new google.maps.Map(document.getElementById('map-canvas'), mapOptions);
    var marker = new google.maps.Marker({
        position: myLatlng,
        map: map
    });
</script>
<script>
    $(document).ready(function(e) {
        $('i.imprimir-direccion').click(function(e) {


            var win = window.open('','printwindow');
            var html = '<html><head><link rel="stylesheet" type="text/css" href="css/estilos.css"><link rel="stylesheet" type="text/css" href="css/bootstrap.min.css"><style>input{display:none} tfoot{display:none} table{font-size:10px} .table>tbody>tr>td{padding:2px !important}</style></head><body>';
            html+='<div style="float:left; width:45%;margin-bottom:10px;">'+$("#direccion-entrega").html()+'</div>'+'<div style="float:left; width:45%;margin-bottom:10px;">'+$("#direccion-entrega").html()+'</div>'+'<div style="float:left; width:45%;margin-bottom:10px;">'+$("#direccion-entrega").html()+'</div>'+'<div style="float:left; width:45%;margin-bottom:10px;">'+$("#direccion-entrega").html()+'</div>'+'<div style="float:left; width:45%;margin-bottom:10px;">'+$("#direccion-entrega").html()+'</div>'+'<div style="float:left; width:45%;margin-bottom:10px;">'+$("#direccion-entrega").html()+'</div>';
            html+='</body></html>';

            console.log(html);

            win.document.write(html);

            win.print();
            win.close();
        });
        $('select[name=cambia-pago]').change(function(e) {

            $.ajax({
                type:"POST",
                data:"id=<?=$_GET['id']?>&pagado="+$(this).val(),
                url:"controllers/AjaxController.php?accion=cambia-pago-pedido",
                success: function(msg){
                    $('#banner').removeClass('hidden');
                    setTimeout(function(){$('#banner').addClass('hidden')}, 3000);
                }

            });


        });
		
		$('#frm_varios').on('submit', function(e) {
			var $self = $(this);
			e.preventDefault();
			$.ajax({
				type: 'post',
				data: $self.serialize(),
				url: $self.attr('action'),
				success: function() {
					alert('Datos guardados correctamente.');
				}
			});
		});
		
		$('[name=frm_modificar_direccion]').on('submit', function(e) {
			var $self = $(this);
			e.preventDefault();
			$.ajax({
				type: 'post',
				data: $self.serialize(),
				url: $self.attr('action'),
				success: function() {
					alert('Datos guardados correctamente.');
					location.reload();
				}
			});
		});
    });
</script>
