$(document).ready(function() {	
	$('#table').dataTable({
		paging: false,
		dom: 'Bfrtip',
        buttons: [
			'csv', 'excel', 'pdf'
        ]
	});
	
	$('#table2').dataTable({
		paging: false,
		dom: 'Bfrtip',
        buttons: [
			'csv', 'excel', 'pdf'
        ],
		"order": [[ 4, "desc" ]]
	});

	$('#table_mas_pedidos').dataTable({
		paging: false,
		dom: 'Bfrtip',
        buttons: [
			'csv', 'excel', 'pdf'
        ],
		"order": [[ 2, "desc" ]]
	});

	$('#dt1, #dt2').datepicker({
		autoclose: true,
		todayHighlight: true,
		format: "dd-mm-yyyy",
		language: "es",
		weekStart: 1
	});

});



