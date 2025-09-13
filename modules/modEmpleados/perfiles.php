
<div class="modal fade" id="modal-perfiles" tabindex="-1" role="dialog" aria-labelledby="myModalLabel" aria-hidden="true">
  <div class="modal-dialog">
    <div class="modal-content">
      <div class="modal-header">
        <button type="button" class="close" data-dismiss="modal" aria-hidden="true">&times;</button>
        <h4 class="modal-title" id="perfilLabel">Crear perfil</h4>
      </div>
      <div class="modal-body">
      	<form name="perfiles" role="form" action="index.php?seccion=Empleados&accion=crear-perfil" method="post">
        	<input type="hidden" name="id_perfil">
        	<div class="form-group">
            	<label for="nombre">Nombre:</label>
                <input type="text" name="nombre" class="form-control">
            </div>
            <div class="form-group">
            	<label for="descripcion">Descripcion:</label>
                <textarea class="form-control" name="descripcion" rows="4"></textarea>
            </div>
        </form>  
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-default" data-dismiss="modal">Cancelar</button>
        <button type="button" class="btn btn-primary submit" data-submit="perfiles">Crear</button>
      </div>
    </div><!-- /.modal-content -->
  </div><!-- /.modal-dialog -->
</div><!-- /.modal -->
<div class="panel panel-info">
  <div class="panel-heading">
    <h3 class="panel-title">Perfiles</h3>
  </div>
  <div class="panel-body">
    <table class="table table-hover table-bordered">
        <thead>
            <tr>
                <th>#</th>
                <th>Nombre</th>
                <th>Descripcion</th>
                <th width="11%">Acciones</th>
            </tr>
        </thead>
        <tbody>
        <? if($objeto->controller->perfiles){
            
            foreach ($objeto->controller->perfiles as $elemento){;?>
            
            <tr>
                <td><?=$elemento->id_perfil?></td>
                <td><?=$elemento->nombre?></td>
                <td><?=$elemento->descripcion?></td>
                <td>
                	<?php if($elemento->id_perfil != 1){ ?>
                	<a href="#" title="Permisos"  data-toggle="modal" data-target="#modal-permisos" class="editar-permisos" data-id="<?=$elemento->id_perfil?>" data-perfil="<?=$elemento->nombre?>"><i class="fa fa-lock fa-2x"></i></a>
                    
                    <a data-target="#modal-perfiles" data-toggle="modal" href="#" title="Editar" class="editar-perfil"  data-id="<?=$elemento->id_perfil?>"><i class="fa fa-edit fa-2x"></i></a>
                    <a href="index.php?seccion=Empleados&accion=eliminar-perfil&id=<?=$elemento->id_perfil?>" title="Eliminar" class="confirmar"><i class="fa fa-trash-o fa-2x"></i></a>
                    <?php }?>
                </td>
            </tr>
            
            <? }?>
        
        <? }else{?>
        <tr>
            <td colspan="4">No hay perfiles actualmente.</td>
        </tr>
        <? }?>
        </tbody>
        
        </table>
  </div>
</div>

<!-- MODAL DE PERMISOS -->
    <div class="modal fade" id="modal-permisos" tabindex="-1" role="dialog" aria-labelledby="permisosLabel" aria-hidden="true">
      <div class="modal-dialog">
        <div class="modal-content">
          <div class="modal-header">
            <button type="button" class="close" data-dismiss="modal" aria-hidden="true">&times;</button>
            <h4 class="modal-title" id="permisosLabel">Modal title</h4>
          </div>
          <div class="modal-body">
              <table class="table table-striped table-hover " id="table-permisos">
                  <thead>
                    <tr>
                      <th>Modulo</th>
                      <th>¿Tiene permiso?</th>
                    </tr>
                  </thead>
              	  <tbody>
                  <form name="edit-permisos">
                  <input type="hidden" name="perfil">
                  <?php foreach($objeto->controller->modulos as $modulo) { ?>
                  	<tr>
                    	<td><?=$modulo->nombre?></td>
                        <td>
                        	<div class="radio">
                              <label>
                                <input type="radio" name="<?=$modulo->nombre?>" value="1">
                                Sí
                              </label>
                            </div>
                            <div class="radio">
                              <label>
                                <input type="radio" name="<?=$modulo->nombre?>" value="0">
                                No
                              </label>
                            </div>
                        </td>
                    </tr>
                  <?php } ?>
                  </form>
                  </tbody>
              </table>
          </div>
          <div class="modal-footer">
            <button type="button" class="btn btn-default" data-dismiss="modal">Cancelar</button>
            <button type="button" class="btn btn-primary" data-dismiss="modal" id="editar-permisos">Guardar</button>
          </div>
        </div>
      </div>
    </div>
