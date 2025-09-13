<div class="modal fade" id="myModal" tabindex="-1" role="dialog" aria-labelledby="myModalLabel" aria-hidden="true">
  <div class="modal-dialog">
    <div class="modal-content">
      <div class="modal-header">
        <button type="button" class="close" data-dismiss="modal" aria-hidden="true">&times;</button>
        <h4 class="modal-title">Modal title</h4>
      </div>
      <div class="modal-body">
        
      </div>
      <div class="modal-footer">
        <button type="button" class="btn btn-default" data-dismiss="modal">Close</button>
        <button type="button" class="btn btn-primary">Save changes</button>
      </div>
    </div><!-- /.modal-content -->
  </div><!-- /.modal-dialog -->
</div><!-- /.modal -->
<script type="text/javascript" src="js/jquery.simplyCountable.js"></script>  
<script type="text/javascript" src="../js/contactform/jquery.validate.min.js"></script>  
<script>
  
	$(document).ready(function(e) {
			
		//validación del formulario
		var formcontacto = $("#newProyect");
	
	formcontacto.validate({
		errorElement: "em",
		errorPlacement: function(error, element) {
			error.appendTo(element.parent("div"));
		},
		rules: {
			nombre:  { required: true, minlength: 3},
			meta_titulo:   { required: true, minlength: 3}
		},
		messages: {
			nombre:  { required: "Obligatorio.", minlength: "M&iacute;nimo 3 car&aacute;cteres."},
			meta_titulo:   { required: "Obligatorio.", minlength: "M&iacute;nimo 3 car&aacute;cteres."}
			
		},
		submitHandler: function(form){
			form.submit();
      	}
	});
	
    });
  </script>
