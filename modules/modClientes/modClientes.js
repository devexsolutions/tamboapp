$(document).ready(function() {
	/*
    if($('#tabla-extended').length){
        $('#tabla-extended').dataTable({
            "aaSorting": [
                [0, "desc"]
            ]

        });
    }
	*/
    $('#simularCliente').on('click',function(){
        id_cliente = $('input[name=id_cliente]').val();
        $.ajax({
            type:"POST",
            url: 'index.php?seccion=Admin&subseccion=loginEnLaWeb',
            data:'id_cliente='+id_cliente,
            success:function(msg){
                console.log(msg);
            }
        })
    })

});
