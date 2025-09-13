<?php foreach($objeto->controller->dias as $dia){
if(count($dia->pedidos)>0) { 
?>

<h3><?=$dia->texto?></h3>
<?php if($dia->pedidos){ ?>
	<div class="row">
    	<div class="timeline-centered row">
        <div class="col-md-11">
		<?php foreach($dia->pedidos as $pedido){ ?>
        	<article class="timeline-entry">
            	<div class="timeline-entry-inner">
                	<div class="timeline-icon tooltip-enlace <?php if($pedido->id_estado == _PEDIDO_SERVIDO_)  echo 'bg-success'; elseif($pedido->id_estado == _PEDIDO_PREPARACION_) echo 'bg-warning';?>" data-original-title="<?=$pedido->estado?>" data-placement="right">
                    </div>
                    <div class="timeline-label">
                    	<div class="row">
                            <div class="col-md-10">
                                <h2><strong>Pedido: </strong> <span class="badge"> <?=$pedido->id_pedido?> </span> - <strong>Cliente:</strong> <a href="index.php?seccion=Clientes&subseccion=form&id=<?=$pedido->cliente->id_cliente?>"><?=$pedido->cliente->nombre. " ".$pedido->cliente->apellidos?> [<?=$pedido->cliente->email?>]</a></h2>
                                <p><strong>Tipo:</strong> <span class="badge"> <?=$pedido->tipo; ?> </span> <strong> Franja de entrega:</strong> De <?=$pedido->franja->inicio?>:00 a <?=$pedido->franja->fin?>:00 el <?=date("d-m-Y", strtotime($pedido->fecha_entrega))?></p>
                            </div>
                            <div class="col-md-1 col-md-offset-1">
                                <?php if($pedido->id_estado == _PEDIDO_PREPARACION_){ ?>
                                  <a class="btn btn-labeled btn-warning" href="index.php?seccion=Envios&subseccion=form&id=<?=$pedido->id_pedido?>">
                                    <span class="btn-label"><i class="fa fa-edit"></i></span>Procesar</a>
                                <?php }else{?>
                                	<a class="btn btn-labeled btn-success" href="index.php?seccion=Envios&subseccion=form&id=<?=$pedido->id_pedido?>&procesado=true">
                                    	<span class="btn-label"><i class="fa fa-eye"></i></span>Ver Envío</a>
                                <?php }?>
                            </div>
                        </div>
                    </div>
                </div>
            </article>
        <?php }?>
        </div>
        </div>
	</div>
<?php }?>
<hr>
<?php } } ?>

