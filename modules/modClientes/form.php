<?php $cliente= $objeto->controller->cliente ?>
<div class="col-md-12 bhoechie-tab-container">
    <div class="col-lg-2 col-md-2 col-sm-2 col-xs-2 bhoechie-tab-menu">
        <div class="list-group">
            <a href="#" class="list-group-item active text-center">
                <i class="fa fa-user fa-3x"></i>
                <br/>Información general
            </a>
            <?php if(isset($_GET[ 'id'])) { ?>
            <a href="#" class="list-group-item text-center">
                <i class="fa fa-home fa-3x"></i>
                <br/>Direcciones
            </a>
            <a href="#" class="list-group-item text-center">
                <i class="fa fa-shopping-cart fa-3x"></i>
                </h4>
            <br/>Pedidos
            </a>
        <?php }?>
    </div>
</div>
<div class="col-lg-9 col-md-9 col-sm-9 col-xs-9 bhoechie-tab">
    <!-- flight section -->
    <div class="bhoechie-tab-content active">
        <h2>Información general</h2>
        <form name="newProyect" id="newProyect" role="form" action="<?=$objeto->controller->form_action?>" method="post" enctype="multipart/form-data">
            <input type="hidden" name="id_cliente" id="id_cliente" value="<?=$cliente->id_cliente?>">
            <div class="row">
                <div class="form-group col-md-3">
                    <label for="nombre">Nombre:</label>
                    <input type="text" name="nombre" id="nombre" class="form-control" value="<?=$cliente->nombre?>">
                </div>
                <div class="form-group col-md-3">
                    <label for="apellidos">Apellidos:</label>
                    <input type="text" name="apellidos" id="apellidos" class="form-control" value="<?=$cliente->apellidos?>">
                </div>

                <div class="form-group col-md-3">
                    <label for="email">Email:</label>
                    <input type="email" name="email" id="email" class="form-control" value="<?=$cliente->email?>">
                </div>
                <div class="form-group col-md-3">
                    <label for="fecha_nacimiento">Fecha de nacimiento:</label>
                    <input type="text" name="fecha_nacimiento" id="fecha_nacimiento" class="form-control datepicker" value="<?=date(" d-m-Y ", strtotime($cliente->fecha_nacimiento))?>">
                </div>

            </div>
            <div class="row">
                <div class="form-group col-md-3">
                    <label for="password">Contraseña:</label>
                    <input type="password" name="password" id="password" class="form-control">
                </div>

                <div class="form-group col-md-3">
                    <label for="password2">Repite contraseña:</label>
                    <input type="password" name="password2" id="password2" class="form-control">
                </div>
                <div class="col-md-2 form-group">
                    <label for="tipo_id">Tipo de identificación:</label>
                    <select name="tipo_id" class="form-control">
                        <option value="dni" <?php if($cliente->tipo_id == 'dni'){?> selected
                                <?php } ?>>DNI</option>
                        <option value="nif" <?php if($cliente->tipo_id == 'nif'){?> selected
                                <?php } ?>>NIF</option>
                        <option value="residencia" <?php if($cliente->tipo_id == 'residencia'){?> selected
                                <?php } ?>>Tarjeta de residencia</option>
                        <option value="pasaporte" <?php if($cliente->tipo_id == 'pasaporte'){?> selected
                                <?php } ?>>Pasaporte</option>
                        <option value="cif" <?php if($cliente->tipo_id == 'cif'){?> selected
                                <?php } ?>>CIF</option>
                    </select>
                </div>
                <div class="col-md-4 form-group">
                    <label for="num_id">Número de identificación:</label>
                    <input type="text" name="num_id" id="num_id" class="form-control" value="<?=$cliente->num_id?>">
                </div>



            </div>
            <div class="row">
                <div class="form-group col-md-3">
                    <label for="telefono">Teléfono:</label>
                    <input type="text" name="telefono" id="telefono" class="form-control" value="<?=$cliente->telefono?>">
                </div>

                <div class="form-group col-md-2">
                    <label for="genero">Género:</label>
                    <select name="genero" class="form-control">
                        <option value="h" <?php if($cliente->genero == 'h'){?> selected
                                <?php } ?>>Hombre</option>
                        <option value="m" <?php if($cliente->genero == 'm'){?> selected
                                <?php } ?>>Mujer</option>
                    </select>
                </div>
                <div class="col-md-3 form-group">
                    <label for="accion_compra">En caso de falta de producto:</label>
                    <select name="accion_compra" class="form-control">
                        <option value="<?=_SUSTITUIR_?>" <?php if($cliente->accion_compra == _SUSTITUIR_){?> selected
                                <?php } ?>>Sustituir</option>
                        <option value="<?=_NO_SERVIR_?>" <?php if($cliente->accion_compra == _NO_SERVIR_){?> selected
                                <?php } ?>>No servir</option>
                    </select>
                </div>
                <div class="col-md-2 form-group">
                    <label for="boletin">Suscrito al boletín:</label>
                    <input type="checkbox" name="boletin" id="boletin" class="form-control" <?php if($cliente->boletin == 1){?> checked
                           <?php } ?>value="1">
                </div>
                <div class="col-md-2 form-group">
                    <label for="activo">Activo:</label>
                    <input type="checkbox" name="activo" id="activo" class="form-control" <?php if($cliente->activo == 1){?> checked
                           <?php } ?>value="1">
                </div>

            </div>
            <div class="row margin-bottom-20">
                <div class="col-lg-12" style="clear:both">
                    <button type="submit" class="btn btn-success pull-left">
                        <?=$objeto->controller->btn_clientes?></button>&nbsp;&nbsp;
                </div>
            </div>
        </form>
    </div>
    <!-- direcciones section -->
    <div class="bhoechie-tab-content">
        <h2>Listado de direcciones de <em><?=$cliente->nombre?></em></h2>
        <a class="btn btn-info margin-bottom-20" id="add-direccion" data-toggle="modal" data-target="#modalDirecciones">Añadir direccion</a>
        <table class="table table-hover table-bordered" <? if($cliente->direcciones){ ?> id="tabla-extended" <?php }?>>
            <thead>
                <tr>
                    <th>#</th>
                    <th>Nombre via</th>
                    <th>Localidad</th>
                    <th>Código Postal</th>
                    <th width="5%">Predeterminada</th>
                    <th>Acciones</th>
                </tr>
            </thead>
            <tbody>
                <? if($cliente->direcciones){ foreach ($cliente->direcciones as $direccion){;?>

                <tr>
                    <td>
                        <?=$direccion->id_direccion?></td>
                    <td>
                        <?=$direccion->nombre_via?></td>
                    <td>
                        <?=$direccion->localidad?></td>
                    <td>
                        <?=$direccion->codigo_postal?></td>
                    <td>
                        <?php if($direccion->predeterminada == 1){ ?>
                        <div class="alert alert-success center-block">Sí</div>
                        <?php }else{ ?>
                        <div class="alert alert-danger center-block">No</div>
                        <?php }?>
                    </td>
                    <td>
                        <a href="#" title="Editar" data-id=<?=$direccion->id_direccion?> class="editar-direccion" data-toggle="modal" data-target="#modalDirecciones"><i class="fa fa-edit fa-2x"></i></a>
                        <a href="index.php?seccion=Clientes&subseccion=listado&accion=eliminar-direccion&id=<?=$direccion->id_direccion?>" title="Eliminar" class="confirmar"><i class="fa fa-trash-o fa-2x"></i></a>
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
        <!-- Modal -->

    </div>

    <!-- hotel search -->
    <div class="bhoechie-tab-content">
        <center>
            <h2>Pedidos del cliente</h2>
            <a class="btn btn-warning pull-right hidden" id="simularCliente">Hacer un pedido para este cliente</a>
            <?php $objeto->controller->listado = $cliente->pedidos; include 'modules/modPedidos/listado.php';?>
        </center>
    </div>
</div>

</div>
<div class="modal fade" id="modalDirecciones" tabindex="-1" role="dialog" aria-labelledby="myModalLabel" aria-hidden="true">
    <div class="modal-dialog">
        <div class="modal-content">
            <div class="modal-header">
                <button type="button" class="close" data-dismiss="modal" aria-hidden="true">&times;</button>
                <h4 class="modal-title" id="myModalLabel">Añadir dirección</h4>
            </div>
            <div class="modal-body">
                <form name="direcciones" id="direcciones" method="post" action="index.php?seccion=Clientes&subseccion=form&tab=1&accion=add-direccion&id=<?=$_GET['id']?>">
                    <input type="hidden" name="id_direccion" id="id_direccion" class="form-control">
                    <div class="row">
                        <div class="col-md-3 form-group">
                            <label for="tipo_via">Tipo de vía</label>
                            <select name="tipo_via" id="tipo_via" class="form-control">
                                <option value="01">Avenida</option>
                                <option value="02">Calle</option>
                                <option value="03">Callej&oacute;n</option>
                                <option value="04">Camino</option>
                                <option value="05">Carretera</option>
                                <option value="06">Glorieta</option>
                                <option value="07">Pasaje</option>
                                <option value="08">Paseo</option>
                                <option value="09">Plaza</option>
                                <option value="10">Poligono</option>
                                <option value="11">Rambla</option>
                                <option value="12">Residencia</option>
                                <option value="13">Ronda</option>
                                <option value="14">Traves&iacute;a</option>
                                <option value="15">Urbanizaci&oacute;n</option>
                                <option value="16">Via</option>
                            </select>

                        </div>
                        <div class="col-md-9 form-group">
                            <label for="nombre_via">Nombre de la vía</label>
                            <input type="text" name="nombre_via" id="nombre_via" class="form-control">
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-2 form-group">
                            <label for="num">Número</label>
                            <input type="text" name="num" id="num" class="form-control">
                        </div>
                        <div class="col-md-2 form-group">
                            <label for="piso">Piso</label>
                            <input type="text" name="piso" id="piso" class="form-control">
                        </div>
                        <div class="col-md-2 form-group">
                            <label for="puerta">Puerta</label>
                            <input type="text" name="puerta" id="puerta" class="form-control">
                        </div>
                        <div class="col-md-2 form-group">
                            <label for="escalera">Escalera</label>
                            <input type="text" name="escalera" id="escalera" class="form-control">
                        </div>
                        <div class="col-md-2 form-group">
                            <label for="bloque">Bloque</label>
                            <input type="text" name="bloque" id="bloque" class="form-control">
                        </div>

                    </div>
                    <div class="row">
                        <div class="col-md-4 form-group">
                            <label for="urbanizacion">Urbanización</label>
                            <input type="text" name="urbanizacion" id="urbanizacion" class="form-control">
                        </div>
                        <div class="col-md-4 form-group">
                            <label for="localidad">Localidad</label>
                            <input type="text" name="localidad" id="localidad" class="form-control" value="Cáceres">
                        </div>
                        <div class="col-md-4 form-group">
                            <label for="codigo_postal">Código Postal</label>
                            <input type="text" name="codigo_postal" id="codigo_postal" class="form-control">
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-4 form-group">
                            <label for="telefono">Teléfono</label>
                            <input type="text" name="telefono" id="telefono" class="form-control">
                        </div>
                        <div class="col-md-4 form-group">
                            <label for="empresa">Empresa</label>
                            <input type="text" name="empresa" id="empresa" class="form-control">
                        </div>
                        <div class="col-md-4 form-group">
                            <label for="cif">CIF</label>
                            <input type="text" name="cif" id="cif" class="form-control">
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-12 form-group">
                            <label for="observaciones">Observaciones</label>
                            <textarea name="observaciones" id="observaciones" class="form-control" rows="4"></textarea>
                        </div>
                    </div>
                    <div class="row">
                        <div class="col-md-9 form-group">
                            <label for="alias">Alias de la dirección</label>
                            <input type="text" name="alias" id="alias" class="form-control">
                        </div>
                        <div class="col-md-3 form-group">
                            <label for="predeterminada">¿Por defecto?</label>
                            <input type="checkbox" name="predeterminada" id="predeterminada" class="form-control" value="1">
                        </div>

                    </div>
                </form>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn btn-default" data-dismiss="modal">Cancelar</button>
                <button type="button" class="btn btn-primary" id="submit-direccion">Guardar</button>
            </div>
        </div>
    </div>
</div>

<script type="text/javascript" src="js/jquery.validate.min.js"></script>
<script>
    $(document).ready(function () {

        $('#add-direccion').click(function(e){
            $('form[name=direcciones]').trigger('reset');
            $('#modalDirecciones').find('h4').html('').html('Añadir dirección');
        });

        $('.editar-direccion').click(function(e) {
            e.preventDefault();

            var data = "id="+$(this).data('id');

            //hacemos una llamada ajax para obtener los datos de la dirección

            $.ajax({
                type:"POST",
                url:"controllers/AjaxController.php?accion=get-direccion",
                data: data,
                success: function(obj){
                    $('#modalDirecciones').find('h4').html('').html('Editar direccion <em>'+obj.alias+'</em>');
                    var $form = $('form[name=direcciones]');
                    $form.find('select[name="tipo_via"] option[value='+obj.tipo_via+']').attr('selected', true);
                    $form.find('input[name="id_direccion"]').val(obj.id_direccion);
                    $form.find('input[name="nombre_via"]').val(obj.nombre_via);
                    $form.find('input[name="num"]').val(obj.num);
                    $form.find('input[name="piso"]').val(obj.piso);
                    $form.find('input[name="puerta"]').val(obj.puerta);
                    $form.find('input[name="escalera"]').val(obj.escalera);
                    $form.find('input[name="bloque"]').val(obj.bloque);
                    $form.find('input[name="urbanizacion"]').val(obj.urbanizacion);
                    $form.find('input[name="telefono"]').val(obj.telefono);
                    $form.find('input[name="empresa"]').val(obj.empresa);
                    $form.find('input[name="cif"]').val(obj.cif);
                    $form.find('input[name="codigo_postal"]').val(obj.codigo_postal);
                    $form.find('input[name="alias"]').val(obj.alias);
                    $form.find('textarea[name="observaciones"]').val(obj.observaciones);
                    if(obj.predeterminada == 1)
                        $form.find('input[name="predeterminada"]').attr('checked', true);
                    $form.attr('action', 'index.php?seccion=Clientes&subseccion=form&id=<?=$_GET['id']?>&accion=editar-direccion&id_direccion='+obj.id_direccion);

                }

            });

        });

        $('#submit-direccion').click(function(e) {
            $('form[name=direcciones]').submit();
        });

        //validación del formulario
        var formcontacto = $("#newProyect");

        formcontacto.validate({
            errorElement: "em",
            errorPlacement: function (error, element) {
                error.appendTo(element.parent("div"));
            },
            rules: {
                nombre: {
                    required: true,
                    minlength: 3
                },
                apellidos: {
                    required: true,
                    minlength: 3
                },
                fecha_nacimiento: {
                    required: true,
                },
                <?php
    if (!isset($_GET['id'])) { ?>
                password: {
                    required: true,
                    minlength: 6,
                },
                password2: {
                    required: true,
                },
                <?php
}?>
                num_id: {
                    required: true,
                },

                telefono: {
                    required: false,
                    number: true,
                    minlength: 9,
                },
                email: {
                    required: true,
                    minlength: 3,
                    email: true
                }
            },
            messages: {
                nombre: {
                    required: "Obligatorio.",
                    minlength: "M&iacute;nimo 3 car&aacute;cteres."
                },
                apellidos: {
                    required: "Obligatorio.",
                    minlength: "M&iacute;nimo 3 car&aacute;cteres."
                },
                fecha_nacimiento: {
                    required: "Obligatorio.",
                },
                <?php
if (!isset($_GET['id'])) { ?>
                password: {
                    required: "Obligatorio.",
                    minlength: "M&iacute;nimo 6 car&aacute;cteres."
                },
                password2: {
                    required: "Obligatorio.",
                },
                <?php
} ?>
                num_id: {
                    required: "Obligatorio.",
                },
                telefono: {
                    required: "Obligatorio.",
                    minlength: "M&iacute;nimo 9 car&aacute;cteres.",
                    number: 'Sólo números'
                },
                email: {
                    required: "Obligatorio.",
                    email: 'Dirección email errónea'
                }

            },
            submitHandler: function (form) {
                form.submit();
            }
        });

        $('#password2').bind('keyup change', function () {

            if ($(this).val() != $('#password').val()) {
                if (!$(this).next('em').hasClass('mismatch')) {
                    $(this).next('em').remove();
                    var em = '<em class="error mismatch">Las contraseñas no coinciden.</em>';
                    $(this).parent().append(em);

                }

            } else
                $(this).next('em').remove();

        });



        $("div.bhoechie-tab-menu>div.list-group>a").click(function (e) {
            e.preventDefault();
            $(this).siblings('a.active').removeClass("active");
            $(this).addClass("active");
            var index = $(this).index();
            $("div.bhoechie-tab>div.bhoechie-tab-content").removeClass("active");
            $("div.bhoechie-tab>div.bhoechie-tab-content").eq(index).addClass("active");
        });
    });
</script>
