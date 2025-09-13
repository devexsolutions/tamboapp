<?php $pedido = $objeto->controller->pedido; ?>
<?php $tpv = $objeto->controller->tpv?>
<?php $error_devolucion = $objeto->controller->error_devolucion?>
<form name="newProyect" id="newProyect" role="form" action="<?=$objeto->controller->form_action?>" method="post">
    <input disabled type="hidden" name="id_pedido" id="id_pedido" value="<?=$pedido->id_pedido?>">
    <input type="hidden" name="id_envio" id="id_envio" value="<?=$pedido->id_envio?>">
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
                <?php if($pedido->id_estado == _PEDIDO_SERVIDO_){ ?>
                <div class="alert alert-success" role="alert">
                    <strong>ESTE PEDIDO YA HA SIDO PROCESADO. PUEDE CONSULTAR LA FACTURA A LA DERECHA DE LISTADO.</strong>
                </div>
                <?php }?>
                <h3>Productos del pedido <a href="index.php?seccion=Envios&accion=imprimir-listado&id=<?=$_GET['id']?>" target="_blank"><i class="fa fa-print"></i></a></h3>
                <table class="table table-hover table-bordered table-striped" id="listado-productos">
                    <thead>
                        <tr>
                            <th colspan="9" align="center">Referencia del envío: <?=$_GET['id']?> <span class="pull-right"><strong>ENTREGA: </strong>De <?=$pedido->franja->inicio?>:00 a <?=$pedido->franja->fin?>:00 el <?=date("d-m-Y", strtotime($pedido->fecha_entrega))?></th>
                        </tr>
                        <tr>
                            <th>Ref.</th>
                            <th>Nombre</th>
                            <th>Unidades</th>
                            <th>P/U</th>
                            <th>En caso de falta</th>
                            <th align="center">Servido</th>
                            <th align="center">Sustituido</th>
                            <th align="center">No servido</th>
                            <th>Sustituido por</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach($pedido->productos as $producto){ ?>
                        <tr>
                            <td><?=$producto->referencia?></td>
                            <td><?=$producto->detalles?></td>
                            <td align="center">
                                <?php if(isset($producto->sustitucion) && $producto->sustitucion->cantidad < $producto->cantidad){?>
                                <span class="envios-rojo"><?=$producto->cantidad?></span>
                                <span class="envios-verde"><?=$producto->sustitucion->cantidad?> <?php if ($producto->venta_peso) echo 'Kg' ?></span>
                                <?php }else {?>
                                <?=$producto->cantidad?> <?php if ($producto->venta_peso) echo 'Kg' ?>
                                <?php }?>
                            </td>
                            <td>
                                <?php if(isset($producto->sustitucion)){?>
                                <span class="envios-rojo"><?=$producto->precio_unidad?> &euro;</span>
                                <span class="envios-verde"><?=$producto->sustitucion->precio?> &euro;</span>
                                <?php }else{ ?>
                                <?=$producto->precio_unidad?> &euro;
                                <?php }?>
                            </td>
                            <td><strong><? if($producto->accion_compra == _SUSTITUIR_) echo 'Sustituir'; else echo 'No servir'?></strong></td>
                            <td align="center"><div class="radio">
                                <label>
                                    <input class="acciones servir" type="radio" name="producto-<?=$producto->id_producto?>" data-id="<?=$producto->id_producto?>" value="<?=_SERVIDO_?>"<?php if($pedido->estado == _SERVIDO__){ ?> disabled<?php }?><?php if($producto->marcado == _SERVIDO_){ ?> checked <?php } ?> <?php if ($producto->accion_compra == 2) { ?> disabled <?php }?>>
                                </label>
                                </div>
                            </td>
                            <td align="center"><div class="radio">
                                <label>
                                    <input class="acciones sustituir" type="radio" name="producto-<?=$producto->id_producto?>" data-id="<?=$producto->id_producto?>" data-unidades="<?=$producto->cantidad?>" value="<?=_SUSTITUIDO_?>"<?php if($pedido->estado == _SERVIDO__){ ?> disabled<?php }?><?php if($producto->marcado == _SUSTITUIDO_){ ?> checked <?php } ?><? if($producto->accion_compra != _SUSTITUIR_){?> data-sustituir=0 <? }?>  <?php if ($producto->accion_compra == 2) { ?> disabled <?php }?>>
                                </label>
                                </div>
                            </td>
                            <td align="center"><div class="radio">
                                <label>
                                    <input class="acciones" type="radio" name="producto-<?=$producto->id_producto?>" data-id="<?=$producto->id_producto?>" value="<?=_NO_SERVIDO_?>"<?php if($pedido->estado == _SERVIDO__){ ?> disabled<?php }?><?php if($producto->marcado == _NO_SERVIDO_){ ?> checked <?php } ?> <?php if ($producto->accion_compra == 2) { ?> disabled <?php }?>>
                                </label>
                                </div>
                            </td>
                            <td>
                                <?php if($producto->sustitucion){?>
                                <input type="hidden" name="id_sustituto_<?=$producto->id_producto?>" value="<?=$producto->sustitucion->id_sustituto?>">

                                <input type="text" name="nombre_sustituto_<?=$producto->id_producto?>" value="Ref: <?=$producto->sustitucion->referencia?>-<?=$producto->sustitucion->nombre?>" disabled class=" form-control">
                                <?php }else{ ?>
                                <input type="hidden" name="id_sustituto_<?=$producto->id_producto?>" value="">
                                <input type="text" name="nombre_sustituto_<?=$producto->id_producto?>" disabled class="hidden form-control">

                                <?php } ?>
                            </td>
                        </tr>
                        <?php } ?>
                    </tbody>
                    <tfoot>
                        <tr><td colspan="9" align="right"><span id="texto-devolucion" data-acumulado="<?=$pedido->reembolso?>">Diferencia Producto Sustituido: <strong><?=number_format($pedido->reembolso * -1, 2)?>&euro;</strong></span></td></tr>
                    </tfoot>
                </table>
            </div>
        </div>
        <div class="col-md-3">
            <?php if($pedido->tipo == 'recogida') { ?>
            <div class="alert alert-danger">Este pedido está marcado para recogida en tienda</div>
            <?php }else { ?>
            <div class="alert alert-danger">Este pedido está marcado para envío a domicilio</div>
            <?php } ?>
            <h4>Dirección de entrega <i class="fa fa-print imprimir-direccion" style="cursor:pointer"></i></h4>
            <div class="jumbotron" id="direccion-entrega">Referencia del envío: <strong><?=$_GET['id']?></strong><?=$pedido->direccion?> <?=$pedido->observaciones_bultos?><hr></div>
            <?php if($pedido->id_estado != _PEDIDO_SERVIDO_){ ?>
			<label>Observaciones del cliente:</label>
            <textarea class="form-control" name="observaciones-cliente" rows="6"><?=$pedido->observaciones?></textarea>
			<?php } ?>
            <?php if($pedido->id_estado != _PEDIDO_SERVIDO_){ ?>
            <div class="margin-bottom-20">
                <label for="observaciones">Observaciones:</label>
                <textarea name="observaciones" class="form-control" id="observaciones" rows="6">
                    <?php if($pedido->bultos){ ?>
                    <?=trim($pedido->bultos)?>
                    <?php }else{ ?>
                    Seco:
                    Refrigerado:
                    Congelado:
                    Otros:
                    Total Bultos:
                    <?php }?>
                </textarea>
            </div>
            <?php }?>
            <?php if($pedido->id_estado == _PEDIDO_SERVIDO_){ ?>
            <a class="btn btn-success btn-block pull-left" href="modules/modEnvios/albaranes/albaran-<?=$_GET['id']?>.pdf" target="_blank">Ver Factura</a>
            <br> <br>  <br>
            <a class="btn btn-success btn-block pull-left" href="index.php?seccion=Pedidos&subseccion=imprimirDireccionPedido&id_pedido=<?=$_GET['id']?>&conFactura=si" target="_blank"><i class="fa fa-truck"></i> Dirección de Entrega y Factura</a>
            <a class="btn btn-success btn-block pull-left" href="index.php?seccion=Pedidos&subseccion=imprimirDireccionPedido&id_pedido=<?=$_GET['id']?>" target="_blank"><i class="fa fa-truck"></i> Dirección de Entrega</a>
            <a class="btn btn-info btn-block pull-left" href="index.php?seccion=Pedidos&subseccion=imprimirPedido&id_pedido=<?=$_GET['id']?>" target="_blank">Información Pedido</a>
            <a class="btn btn-info btn-block pull-left" href="index.php?seccion=Envios&accion=imprimir-listado&id=<?=$_GET['id']?>" target="_blank">Hoja de Preparación</a>
            <script>
                $(document).ready(function(e) {
                    $('input.acciones').attr('disabled', 'disabled');
                });
            </script>
            <?php }else{ ?>
            <?php if($error_devolucion === true){ ?>
            <div class="alert alert-danger text-justify">
                HA HABIDO UN ERROR CON LA DEVOLUCIÓN AUTOMÁTICA. <br>MARQUE EL SIGUIENTE CHECK PARA VOLVER A INTENTAR LA DEVOLUCIÓN AUTOMÁTICA. DE LO CONTRARIO SE PROCESARÁ EL PEDIDO Y TENDRÁ QUE HACER LA DEVOLUCIÓN DE MANERA MANUAL<br>
                <div class="checkbox">
                    <label>
                        <input type="checkbox" name="devolucion-automatica" <?php if($error_devolucion != true) { ?> checked <?php }?>> Intentar de nuevo la devolución automática
                    </label>
                </div>
            </div>
            <?php }?>
            <a class="btn btn-success btn-block pull-left" id="comprobar-servido">Marcar como servido</a>
            <a href="/azuanet/?seccion=Envios&subseccion=accion-compra&idp=<?php echo $_GET['id']; ?>&accion=0" class="btn btn-info btn-block pull-left">Poner todos los productos a SUSTITUIR</a>
            <a href="/azuanet/?seccion=Envios&subseccion=accion-compra&idp=<?php echo $_GET['id']; ?>&accion=1" class="btn btn-info btn-block pull-left">Poner todos los productos a NO SERVIR</a>
            <?php } ?>

            <div class="alert alert-danger alerta hidden" role="alert">...</div>
        </div>


    </div>


</form>
<a class="modal-action" data-toggle="modal" data-target="#myModal"></a>
<?php if($tpv && $tpv->importe > 0 && $pedido->id_estado != _PEDIDO_SERVIDO_){ ?>

	<?php
	/*
	if (!isset($_GET['dev'])) { ?>
	<form name="tpv" action="<?=$tpv::URL_TPV?>" method="POST">
		<input type="hidden" name="Ds_SignatureVersion" value="<?=$tpv->version?>"/>
		<input type="hidden" name="Ds_MerchantParameters" value="<?=$tpv->parametros?>"/>
		<input type="hidden" name="Ds_Signature" value="<?=$tpv->firma?>"/>
		<input type="submit" value="Pagar ahora" >
	</form>
	<?php } else {*/ 

	$action = $tpv->getPath();
	if ($tpv->importe < $pedido->total) {
		$action .= '&TIPO_ANU=P';
	}
	?>
	<form name="tpv" action="index.php?seccion=Envios&accion=procesar-devolucion" method="post" enctype="application/x-www-form-urlencoded">
	<?php echo $tpv->getFormHiddens(); ?>
		<input type="hidden" name="action" value="<?php echo $action; ?>">
		<button type="submit">Pagar ahora</button>
	</form>
		
			
	<?php // } ?>

<?php }?>
<script src="js/jquery.gritter.min.js"></script>
