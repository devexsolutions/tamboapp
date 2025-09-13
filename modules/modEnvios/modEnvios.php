<div class="row col-md-12">
    <div class="panel panel-success">
        <div class="panel-heading">
            <h3 class="panel-title grab">

                <?=$objeto->controller->center_title?>


            </h3>
        </div>
        <div class="panel-body">
            <? include "./modules/mod".$_GET['seccion']."/".$_GET['subseccion'].'.php'?>
        </div>
    </div>
</div>
<input type="hidden" name="sustituido">
<!-- Modal -->
<div class="modal fade" id="modalConfirmacionEnvio" tabindex="-1" role="dialog" aria-labelledby="modalConfirmacionEnvio" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <button type="button" class="close" data-dismiss="modal"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
                <h4 class="modal-title" id="myModalLabel">Preparando envío. No cierre la página</h4>
            </div>
            <div class="modal-body">
                <div class="progress progress-striped active" id="progreso">
                    <div class="progress-bar" role="progressbar" aria-valuenow="100" aria-valuemin="0" aria-valuemax="100" style="width: 100%">
                        <span class="sr-only">45% completado</span>
                    </div>
                </div>
            </div>
            <div class="modal-footer">
                &nbsp;
            </div>
        </div>
    </div>
</div>



<div class="modal fade" id="myModal" tabindex="-1" role="dialog" aria-labelledby="myModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <button type="button" class="close" data-dismiss="modal"><span aria-hidden="true">&times;</span><span class="sr-only">Close</span></button>
                <h4 class="modal-title" id="myModalLabel">Buscar producto (por referencia, nombre...)</h4>
            </div>
            <div class="modal-body" id="modal-body">
                <input type="text" class="form-control" id="buscar-productos">
            </div>
            <div class="modal-footer">
                <div class="pull-left form-group ">
                    <input type="text" name="unidades-sustituido" class="form-control" style="display:inline"> <span style="display:inline">unidades</span>
                </div>
                <button type="button" class="btn btn-default cancelar-sustituido" data-dismiss="modal">Cancelar</button>
                <button type="button" class="btn btn-primary sustituir-producto" data-dismiss="modal">Guardar</button>
            </div>
        </div>
    </div>
</div>
