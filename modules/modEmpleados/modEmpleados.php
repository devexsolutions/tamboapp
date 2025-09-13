<div class="col-md-12">
        <div class="panel panel-success">
            <div class="panel-heading">
                <h3 class="panel-title grab">
        
                        <?=$objeto->controller->center_title?>
        
                    
                </h3>
            </div>
            <div class="panel-body">
            	<div class="row margin-bottom-20">
                	<div class="col-md-12">
                        <a href="#" class="btn btn-warning" data-toggle="modal" data-target="#modal-empleados" id="crear-empleado">Nuevo empleado</a>
                        <a href="#" class="btn btn-warning" data-toggle="modal" data-target="#modal-perfiles" id="crear-perfil">Nuevo perfil</a>
                        <div class="alert alert-success hidden">
                        </div>
					</div>
                </div>
                <div class="row">
                	<div class="col-md-6"><? include "./modules/modEmpleados/empleados.php"?></div>
                    <div class="col-md-6"><? include "./modules/modEmpleados/perfiles.php"?></div>
                </div>
            
            </div>
        </div>
    </div>
    
    
    <script type="text/javascript" src="./modules/mod<?=$_GET['seccion']?>/mod<?=$_GET['seccion']?>.js"></script>
