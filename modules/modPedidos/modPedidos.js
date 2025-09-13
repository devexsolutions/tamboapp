$(document).ready(function() {
    $('#tabla-extended').dataTable({
        "aaSorting": [
            [0, "desc"]
        ]

    });
    var html = '<table class="table table-hover table-bordered table-striped">'+$("#listado-productos").html()+'</table>';
    $("#buscar-productos").autocomplete({
        appendTo: "#form-addPedidos",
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
        $('input[name=id_producto]').val(ui.item.id);
    });
});

$(document).on('click','i.imprimir',function(e) {
    $form = $('form[name="form-imprimir"]');
    console.log($form.serializeArray());
    $form.submit();
});

