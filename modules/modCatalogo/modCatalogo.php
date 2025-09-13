<div class="row col-md-12">
        <div class="panel panel-success">
            <div class="panel-heading">
                <h3 class="panel-title grab">

                        <?=$objeto->controller->center_title?>


                </h3>
            </div>
            <div class="panel-body">
                <?php switch($_GET['subseccion']){
                    case 'productos':
                    default:
                        if($objeto->controller->producto) $include = 'ficha-producto';
                        else $include = 'listado-productos';
                        break;

                    case 'categorias':
                    case 'categorias-sin-asociar':
                        $include = 'listado-categorias';

                }
                ?>
            <? include "./modules/mod".$_GET['seccion']."/".$include.'.php'?>
            </div>
        </div>
</div>


