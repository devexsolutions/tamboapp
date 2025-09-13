<table class="table table-hover table-bordered" id="tabla-extended">
<thead>
	<tr>
    	<th>#</th>
    	<th>Nombre</th>
        <th>Meta Título</th>
        <th>Url Amigable</th>
        <th>Url para código</th>
        <th>Acciones</th>
    </tr>
</thead>
<tbody>
<? if($objeto->controller->listado){
	
	foreach ($objeto->controller->listado as $elemento){;?>
    
    <tr>
    	<td><?=$elemento->id?></td>
    	<td><?=$elemento->nombre?></td>
        <td><?=$elemento->meta_titulo?></td>
        <td><?=$elemento->url?></td>
        <td><pre>[Link::<?=$elemento->id?>]</pre></td>
        <td>
        	<a href="index.php?seccion=Seo&subseccion=form&accion=edit&id=<?=$elemento->id?>" title="Editar"><i class="fa fa-edit fa-2x"></i></a>
        	<a href="index.php?seccion=Seo&subseccion=listado&accion=remove&id=<?=$elemento->id?>" title="Eliminar" class="confirmar"><i class="fa fa-trash-o fa-2x"></i></a>
		</td>
    </tr>
    
    <? }?>

<? }else{?>
<tr>
	<td colspan="4">No hay secciones actualmente.</td>
</tr>
<? }?>
</tbody>

</table>