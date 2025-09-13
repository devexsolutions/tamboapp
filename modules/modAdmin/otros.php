<form name="bloque1" method="post" action="<?=$_SERVER['REQUEST_URI']?>">
    <div class="row">
        <div class="col-md-12">
            <h3>Otras Configuraciones</h3>
        </div>
    </div>
    <hr>
    <div class="row">
        <div class="col-md-3">
            <div class="form-group">
                <label for="AZ_WEBMAIL">Prefijo de facturas:</label>
                <input type="text" class="form-control" name="AZ_FACTURAS_PREFIJO" value="<?=AZ_FACTURAS_PREFIJO?>">
            </div>

        </div>
        <div class="col-md-3">
            <div class="form-group">
                <label for="AZ_WEB_NAME">Gastos de envío</label>
                <input type="text" class="form-control" name="_PORTES_" value="<?=_PORTES_?>">
            </div>
        </div>
        <div class="col-md-3">
            <div class="form-group">
                <label for="AZ_WEB_NAME">Gastos de recogida en tienda</label>
                <input type="text" class="form-control" name="_PORTES_RECOGIDA_" value="<?=_PORTES_RECOGIDA_?>">
            </div>
        </div>
        <div class="col-md-3">
            <div class="form-group">
                <label for="AZ_DESTACADA">Categoría destacada</label>
                <input type="text" class="form-control" name="AZ_DESTACADA" value="<?=AZ_DESTACADA?>">
            </div>
        </div>
    </div><!-- FIN DIV.ROW-->
    <hr>
    <div class="row">
        <div class="col-md-12">
            <h3>Gastos de envío gratis entre fechas</h3>
        </div>
    </div>
    <hr>
    <div class="row">
        <div class="col-md-3">
            <div class="checkbox">
                <label>
                    <input type="checkbox" name="AZ_PORTES_GRATIS_FECHA_ACTIVO" <?php if(constant('AZ_PORTES_GRATIS_FECHA_ACTIVO') == 1){ ?>checked <?php }?> value="1"> Activar esta opción
                </label>
            </div>
        </div>
        <div class="col-md-3">
            <div class="form-group">
                <label for="AZ_PORTES_GRATIS_FECHA_INICIO">Inicio de la promoción (incluido)</label>
                <input type="text" class="form-control datepicker" name="AZ_PORTES_GRATIS_FECHA_INICIO" value="<?=AZ_PORTES_GRATIS_FECHA_INICIO?>">
            </div>
        </div>
        <div class="col-md-3">
            <div class="form-group">
                <label for="AZ_PORTES_GRATIS_FECHA_FIN">Fin de la promoción (incluido)</label>
                <input type="text" class="form-control datepicker" name="AZ_PORTES_GRATIS_FECHA_FIN" value="<?=AZ_PORTES_GRATIS_FECHA_FIN?>">
            </div>
        </div>
        <div class="col-md-3">
            <div class="form-group">
                <label for="AZ_PORTES_GRATIS_FECHA_IMPORTE">Importe mínimo del carrito</label>
                <input type="num" step="0.1" class="form-control" name="AZ_PORTES_GRATIS_FECHA_IMPORTE" value="<?=AZ_PORTES_GRATIS_FECHA_IMPORTE?>">
            </div>
        </div>
    </div><!-- FIN DIV.ROW-->
    <hr>
    <div class="row">
        <div class="col-md-12">
            <h3>Gastos de envío gratis para las primeras compras</h3>
        </div>
    </div>
    <hr>
    <div class="row">
        <div class="col-md-3">
            <div class="checkbox">
                <label>
                    <input type="checkbox" name="AZ_PORTES_GRATIS_PRIMERAS_COMPRAS_ACTIVO" <?php if(constant('AZ_PORTES_GRATIS_PRIMERAS_COMPRAS_ACTIVO') == 1){ ?>checked <?php }?> value="1"> Activar esta opción
                </label>
            </div>
        </div>
        <div class="col-md-3">
            <div class="form-group">
                <label for="AZ_PORTES_GRATIS_PRIMERAS_COMPRAS_TOTAL_PEDIDOS">Número de pedidos con portes gratis</label>
                <input type="text" class="form-control" name="AZ_PORTES_GRATIS_PRIMERAS_COMPRAS_TOTAL_PEDIDOS" value="<?=AZ_PORTES_GRATIS_PRIMERAS_COMPRAS_TOTAL_PEDIDOS?>">
            </div>
        </div>
        <div class="col-md-3">
            <div class="form-group">
                <label for="AZ_PORTES_GRATIS_PRIMERAS_COMPRAS_IMPORTE">Importe mínimo del carrito</label>
                <input type="num" step="0.1" class="form-control" name="AZ_PORTES_GRATIS_PRIMERAS_COMPRAS_IMPORTE" value="<?=AZ_PORTES_GRATIS_PRIMERAS_COMPRAS_IMPORTE?>">
            </div>
        </div>
        <div class="col-md-12" style="clear:both">
            <button type="submit" class="btn btn-success pull-left">Modificar</button>&nbsp;&nbsp;
        </div>
    </div><!-- FIN DIV.ROW-->
</form>
