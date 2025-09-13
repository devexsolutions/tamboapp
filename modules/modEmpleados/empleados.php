

<div class="modal fade" id="modal-empleados" tabindex="-1" role="dialog" aria-labelledby="myModalLabel" aria-hidden="true">
  <div class="modal-dialog">
    <div class="modal-content">
      <div class="modal-header">
        <button type="button" class="close" data-dismiss="modal" aria-hidden="true">&times;</button>
        <h4 class="modal-title" id="empleadosLabel">Crear empleado</h4>
      </div>
      <div class="modal-body">
      	<form name="empleados" role="form" action="index.php?seccion=Empleados&accion=crear-empleado" method="post">
        <input type="hidden" name="id_empleado">
        	<div class="form-group">
            	<label for="nombre">Nombre:</label>
                <input type="text" name="nombre" class="form-control" maxlength="60">
            </div>
            <div class="form-group">
            	<label for="email">Email:</label>
                <input type="email" name="email" class="form-control">
            </div>
            <div class="form-group">
            	<label for="password">Contraseña:</label>
                <input type="password" name="password" class="form-control">
            </div>
            <div class="form-group">
            	<label for="password">Perfil:</label>
                <select name="id_perfil" class="form-control">
                	<?php foreach($objeto->controller->perfiles as $elemento){ ?>
                    <option value="<?=$elemento->id_perfil?>"><?=$elemento->nombre?></option>
                    <?php }?>
                </select>
            </div>
        </form>  
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-default" data-dismiss="modal">Cancelar</button>
        <button type="button" class="btn btn-primary submit" data-submit="empleados">Crear</button>
      </div>
    </div><!-- /.modal-content -->
  </div><!-- /.modal-dialog -->
</div><!-- /.modal -->

<div class="panel panel-info">
  <div class="panel-heading">
    <h3 class="panel-title">Listado de empleados</h3>
  </div>
  <div class="panel-body">
    <table class="table table-hover table-bordered">
        <thead>
            <tr>
                <th>#</th>
                <th>Nombre</th>
                <th>Email</th>
                <th>Perfil</th>
                <th>Acciones</th>
            </tr>
        </thead>
        <tbody>
        <? if($objeto->controller->empleados){
            
            foreach ($objeto->controller->empleados as $elemento){;?>
            
            <tr>
                <td><?=$elemento->id_empleado?></td>
                <td><?=$elemento->nombre?></td>
                <td><?=$elemento->email?></td>
                <td><?=$elemento->perfil?></td>
                <td>
                    <a href="#" data-toggle="modal" data-target="#modal-empleados" class="editar-empleado" data-id="<?=$elemento->id_empleado?>"title="Editar"><i class="fa fa-edit fa-2x"></i></a>
                    <a href="index.php?seccion=Empleados&accion=eliminar-empleado&id=<?=$elemento->id_empleado?>" title="Eliminar" class="confirmar"><i class="fa fa-trash-o fa-2x"></i></a>
                </td>
            </tr>
            
            <? }?>
        
        <? }else{?>
        <tr>
            <td colspan="5">No hay empleados actualmente.</td>
        </tr>
        <? }?>
        </tbody>
        
        </table>
  </div>
</div>
