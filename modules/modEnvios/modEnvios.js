$(document).ready(function(e) {
    if($('#observaciones').length){
        texto = $('#observaciones').val().split('\n');
        html = new Array;
        texto.forEach(function(element){
            html.push(element.trim());
        })
        $('#observaciones').val(html.join('\n'))
    }

    $('i.imprimir').click(function(e) {

        var win = window.open('', 'printwindow');
        win.document.write('<html><head><link rel="stylesheet" type="text/css" href="css/estilos.css"><link rel="stylesheet" type="text/css" href="css/bootstrap.min.css"><style>input{display:none} tfoot{display:none} table{font-size:10px} .table>tbody>tr>td{padding:2px !important}</style></head><body><table class="table table-hover table-bordered table-striped">');
        win.document.write($("#listado-productos").html());
        win.document.write('</table></body></html>');
        win.print();
        win.close();
    });
    $('i.imprimir-direccion').click(function(e) {


        var win = window.open('', 'printwindow');
        var html = '<html><head><link rel="stylesheet" type="text/css" href="css/estilos.css"><link rel="stylesheet" type="text/css" href="css/bootstrap.min.css"><style>input{display:none} tfoot{display:none} table{font-size:10px} .table>tbody>tr>td{padding:2px !important}</style></head><body>';
        html += '<div style="float:left; width:45%">' + $("#direccion-entrega").html() + '</div>' + '<div style="float:left; width:45%">' + $("#direccion-entrega").html() + '</div>' + '<div style="float:left; width:45%">' + $("#direccion-entrega").html() + '</div>' + '<div style="float:left; width:45%">' + $("#direccion-entrega").html() + '</div>' + '<div style="float:left; width:45%">' + $("#direccion-entrega").html() + '</div>' + '<div style="float:left; width:45%">' + $("#direccion-entrega").html() + '</div>';
        html += '</body></html>';

        console.log(html);

        win.document.write(html);

        win.print();
        win.close();
    });
    $('input[type=radio]').click(function(e) {
        var data = 'id_producto=' + $(this).data('id') + '&id_envio=' + $('#id_envio').val() + '&accion=' + $(this).val();
        var $this = $(this);
        $.ajax({
            type: "POST",
            url: "controllers/AjaxController.php?accion=cambia-estado-producto",
            data: data,
            success: function(msg) {
                if(!$this.hasClass('sustituir'))
                    location.reload();
            }
        });
    });

    $('#comprobar-servido').click(function(e) {

        var alerta = false;
        $('input[name^=producto-]').each(function(index, element) {

            if (!$(this).val()) {

                alerta = true;

            }

        });

        if (alerta === true) {
            $('.alerta').html('Tiene que marcar todos los productos del listado para proceder').removeClass('hidden');
            setTimeout(
                function() {
                    $('.alerta').addClass('hidden');
                }, 5000);
        } else {

            if (confirm('Esta acción enviará un email al cliente informándole del cambio de estado, y procesará el envío. No se podrá volver a modificar el envío. Si está seguro pulse ACEPTAR')) {
                if (($('form[name=tpv]').length && !$('input[name=devolucion-automatica]').length ) || ($('form[name=tpv]').length && $('input[name=devolucion-automatica]').is(':checked'))){
                    $.ajax({
                        type: "POST",
                        url: "controllers/AjaxController.php?accion=guardar-observaciones",
                        data: "observaciones="+$('textarea[name=observaciones]').val(),
                        success: function(msg){
                            $('form[name=tpv]').submit();
                        }
                    });
                }
                else
                    $.ajax({
                        type: "POST",
                        url: "controllers/AjaxController.php?accion=procesar-envio",
                        data: 'id_envio=' + $('#id_envio').val() + '&id_pedido=' + $('#id_pedido').val() + '&observaciones=' + $('#observaciones').val(),
                        async: true,
                        beforeSend: function() {
                            $('#modalConfirmacionEnvio').modal('toggle')

                        },
                        success: function(msg) {
                            document.location = 'index.php?seccion=Envios&subseccion=form&procesado=true&id=' + $('#id_pedido').val();
                        }
                    });
            }

        }

    });

    $('.servir').click(function(e) {
        sustituto = $('input[name=id_sustituto_' + $(this).data('id') + ']').val();
        if (sustituto) {
            var sustituido = $(this).data('id'),
                id_envio = $('#id_envio').val();
            data = "id_sustituido=" + sustituido + "&id_sustituto=" + sustituto + '&id_envio=' + id_envio;
            $.ajax({
                type: "POST",
                url: "controllers/AjaxController.php?accion=eliminar-sustitucion",
                data: "id_sustituido=" + sustituido + "&id_sustituto=" + sustituto + '&id_envio=' + id_envio,
                success: function(msg) {
                    location.reload();
                },
            });
        }
    });
    $('.sustituir').click(function(e) {
        $('input[name=sustituido]').val($(this).data('id'));
        $('input[name=unidades-sustituido]').val($(this).data('unidades'));
        console.log($(this).data('sustituir'));
        if($(this).data('sustituir') == 0){

            $('#buscar-productos').attr('disabled', 'disabled');
        }else
            $('#buscar-productos').attr('enabled', 'enabled');
        /*if($(this).data('unidades') <=1)
            $('input[name=unidades-sustituido]').attr('disabled', 'disabled');
        else*/
        $('input[name=unidades-sustituido]').attr('enabled', 'enabled');
        $('.modal-action').click();
    });

    $("#buscar-productos").autocomplete({
        appendTo: "#modal-body",
        source: function(request, response) {
            $.ajax({
                url: 'controllers/AjaxController.php?accion=listar-productos',
                dataType: "json",
                data: {
                    search: request.term
                },
                success: function(data) {
                    response($.map(data, function(item) {
                        return {
                            label: "Ref:" + item.referencia + "-" + item.texto_web + " / PRECIO: " + item.precio,
                            value: "Ref:" + item.referencia + "-" + item.texto_web,
                            id: item.id_producto
                        }
                    }));
                },
            });
        },
        minLength: 3,
        open: function(event, ui) {
            $(".ui-autocomplete").css("z-index", 1000);
        }
    }).on("autocompleteselect", function(event, ui) {

        $('input[name=id_sustituto_' + $('input[name=sustituido]').val() + ']').val(ui.item.id);
        $('input[name=nombre_sustituto_' + $('input[name=sustituido]').val() + ']').val(ui.item.value);
    });
    $('.cancelar-sustituido').click(function(e){
        sustituido = $('input[name=sustituido]').val();
        id_pedido = $('#id_pedido').val();
        id_envio = $('#id_envio').val();
        $.ajax({
            type: "POST",
            url: "controllers/AjaxController.php?accion=controlar-sustituido",
            data: "id_sustituido=" + sustituido + '&id_pedido=' + id_pedido+'&id_envio=' + id_envio,
            success: function(msg) {

                location.reload();
            },
        });
    })
    $('.sustituir-producto').click(function(e) {

        var sustituido = $('input[name=sustituido]').val(),
            sustituto = $('input[name=id_sustituto_' + $('input[name=sustituido]').val() + ']').val(),
            cantidad = $('input[name=unidades-sustituido]').val(),
            id_envio = $('#id_envio').val();
        $('input[name=nombre_sustituto_' + $('input[name=sustituido]').val() + ']').removeClass('hidden');
        $("#buscar-productos").val('');
        $.ajax({
            type: "POST",
            url: "controllers/AjaxController.php?accion=sustituir-producto",
            data: "id_sustituido=" + sustituido + "&id_sustituto=" + sustituto + '&id_envio=' + id_envio+'&unidades='+cantidad,
            success: function(msg) {
                location.reload();
            },
        });

    });
	
    $('#observaciones').on('keyup',function(){
        observaciones = $(this).val();
        $.ajax({
            type:"POST",
            data:"observaciones="+observaciones,
            url:"controllers/AjaxController.php?accion=guardar-observaciones"
        });
    });
	
    $('[name=observaciones-cliente]').on('keyup',function(){
        var self = $(this);
		$.ajax({
            type:"POST",
            data: {id: $('#id_pedido').val(), value: self.val()},
            url:"controllers/AjaxController.php?accion=guardar-observaciones-cliente"
        });
    });
	
});

