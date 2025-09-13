<table class="table table-hover table-bordered" id="tabla-extended">
<thead>
	<tr>
    	<th>#</th>
    	<th>Cliente</th>
        <th>Email</th>
        <th>Franja de entrega</th>
        <th>Estado</th>
        <th>Acciones</th>
    </tr>
</thead>
<tbody>
<? if($objeto->controller->listado){
	
	foreach ($objeto->controller->listado as $elemento){;?>
    
    <tr>
    	<td><?=$elemento->id_pedido?></td>
    	<td><?=$elemento->cliente->nombre. " ".$elemento->cliente->apellidos?></td>
        <td><?=$elemento->cliente->email?></td>
        <td>De <?=$elemento->franja->inicio?>:00 a <?=$elemento->franja->fin?>:00 el <?=date("d-m-Y", strtotime($elemento->fecha_entrega))?></td>
        <td><?=utf8_encode($elemento->estado)?></td>
        <td>
        	<a href="index.php?seccion=Envios&subseccion=form&id=<?=$elemento->id_pedido?>" title="Preparar"><i class="fa fa-edit fa-2x"></i></a>
		</td>
    </tr>
    
    <? }?>

<? }else{?>
<tr>
	<td colspan="6">No hay pedidos actualmente.</td>
</tr>
<? }?>
</tbody>

</table>