<form name="bloque1" method="post" action="<?=$_SERVER['REQUEST_URI']?>&accion=bloque1">
<div class="row">
	<div class="col-md-12">
    	<h3>Diseño web</h3>
		<p>Aquí podrá escoger las distintas opciones de configuración que ofrece el sistema. Además, podrá subir los distintos logos que utiliza la web</p>
    </div>
	<div class="col-md-4">
    	<h4>Barra superior</h4>
        <p>La barra superior incluye el menú de idiomas y varios enlaces como sección de ayuda o login. Puede escoger si mostrar la barra o no.</p>
        <div class="form-inline">
        	<label for="AZ_ESTRUCTURA_TOP">¿Mostrar la barra superior?</label>
            <div class="radio">
              <label>
                <input type="radio" class=" control-label" name="AZ_ESTRUCTURA_TOP" id="optionsRadios1" value="true" <?php if(AZ_ESTRUCTURA_TOP =='true') {?> checked <?php } ?>>
                Sí&nbsp;&nbsp;
              </label>
            </div>
            <div class="radio">
              <label>
                <input type="radio" class=" control-label" name="AZ_ESTRUCTURA_TOP" id="optionsRadios2" value="false" <?php if(AZ_ESTRUCTURA_TOP =='false') {?> checked <?php } ?>>
                No
              </label>
            </div>
        </div>
        
    </div>
    <div class="col-md-4">
    	<h4>Footer</h4>
        <p>El footer es una estructura compleja que además de enlaces puede contener google maps, imágenes, formulario de newsletter, etc...</p>
        <div class="form-inline">
        	<label for="AZ_ESTRUCTURA_FOOTER">¿Mostrar la barra superior?</label>
            <div class="radio">
              <label>
                <input type="radio" class=" control-label" name="AZ_ESTRUCTURA_FOOTER" id="optionsRadios1" value="true" <?php if(AZ_ESTRUCTURA_FOOTER =='true') {?> checked <?php } ?>>
                Sí&nbsp;&nbsp;
              </label>
            </div>
            <div class="radio">
              <label>
                <input type="radio" class=" control-label" name="AZ_ESTRUCTURA_FOOTER" id="optionsRadios2" value="false" <?php if(AZ_ESTRUCTURA_FOOTER =='false') {?> checked <?php } ?>>
                No
              </label>
            </div>
        </div>
    </div>
    <div class="col-md-4">
    	<h4>Barra Copyright</h4>
        <p>La barra de copyright incluye enlaces y el logo de la página web</p>
        <div class="form-inline">
        	<label for="AZ_ESTRUCTURA_COPYRIGHT">¿Mostrar la barra superior?</label>
            <div class="radio">
              <label>
                <input type="radio" class=" control-label" name="AZ_ESTRUCTURA_COPYRIGHT" id="optionsRadios1" value="true" <?php if(AZ_ESTRUCTURA_COPYRIGHT =='true') {?> checked <?php } ?>>
                Sí&nbsp;&nbsp;
              </label>
            </div>
            <div class="radio">
              <label>
                <input type="radio" class=" control-label" name="AZ_ESTRUCTURA_COPYRIGHT" id="optionsRadios2" value="false" <?php if(AZ_ESTRUCTURA_COPYRIGHT =='false') {?> checked <?php } ?>>
                No
              </label>
            </div>
        </div>
    </div>
    <div class="col-md-12" style="clear:both">
    	<button type="submit" class="btn btn-success pull-left">Modificar</button>&nbsp;&nbsp;
	</div>
</div><!-- FIN DIV.ROW-->
</form>
<hr>
<div class="row">
	<div class="col-md-12"><h3>Logos:</h3></div>
    <div class="col-md-4">
    </div>
    <div class="col-md-4">
    </div>
    <div class="col-md-4">
    </div>
</div><!-- FIN DIV.ROW-->
<hr>
<div class="row">
	<div class="col-md-12">
    	<h3>CSS:</h3>
        <p>Desde aquí podrá modificar el css de la página web</p>
        <textarea name="contenido" id="codemirror"><?=file_get_contents('../css/style.css');?></textarea>
    </div>
    
</div><!-- FIN DIV.ROW-->

<script type="text/javascript" src="js/codemirror.min.js"></script>
<script type="text/javascript" src="js/codemirror/fullscreen.js"></script>
<script>
    var editor = CodeMirror.fromTextArea(document.getElementById("codemirror"), {
      lineNumbers: true,
      mode: "text/css",
      matchBrackets: true
    });
</script>