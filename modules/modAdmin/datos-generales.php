<form name="bloque1" method="post" action="<?=$_SERVER['REQUEST_URI']?>">
<div class="row">
	<div class="col-md-12">
    	<h3>Datos generales de la web</h3>
    </div>
</div>
<hr>
<div class="row">
	<div class="col-md-3">
        <div class="form-group">
        	<label for="AZ_WEBMAIL">Email de contacto:</label>
            <input type="text" class="form-control" name="AZ_WEBMAIL" value="<?=AZ_WEBMAIL?>">
            <label for="shorcode">Shortcode:</label><pre>[Config::AZ_WEBMAIL]</pre>
        </div>
        
    </div>
    <div class="col-md-3">
    	<div class="form-group">
        	<label for="AZ_WEB_NAME">Nombre de la Empresa / Web:</label>
            <input type="text" class="form-control" name="AZ_WEB_NAME" value="<?=AZ_WEB_NAME?>">
            <label for="shorcode">Shortcode:</label><pre>[Config::AZ_WEB_NAME]</pre>
        </div>
    </div>
    <div class="col-md-3">
		<div class="form-group">
			<label for="AZ_LAT">Latitud</label>
			<input type="text" class="form-control" name="AZ_LAT" value="<?=AZ_LAT?>">
            <label for="shorcode">Shortcode:</label><pre>[Config::AZ_LAT]</pre>
		</div>
        
	</div>
	<div class="col-md-3">
		<div class="form-group">
			<label for="AZ_LONG">Longitud</label>
			<input type="text" class="form-control" name="AZ_LONG" value="<?=AZ_LONG?>">
            <label for="shorcode">Shortcode:</label><pre>[Config::AZ_LONG]</pre>
		</div>
	</div>
    <hr>
    <div class="col-md-4">
        <div class="form-group">
        	<label for="AZ_NOMBRE_SOCIAL">Nombre Social:</label>
            <input type="text" class="form-control" name="AZ_NOMBRE_SOCIAL" value="<?=AZ_NOMBRE_SOCIAL?>">
            <label for="shorcode">Shortcode:</label><pre>[Config::AZ_NOMBRE_SOCIAL]</pre>
        </div>
        
    </div>
    <div class="col-md-4">
    	<div class="form-group">
        	<label for="AZ_CIF">CIF:</label>
            <input type="text" class="form-control" name="AZ_CIF" value="<?=AZ_CIF?>">
            <label for="shorcode">Shortcode:</label><pre>[Config::AZ_CIF]</pre>
        </div>
    </div>
    <div class="col-md-4">
		<div class="form-group">
			<label for="AZ_DIRECCION">Dirección:</label>
			<input type="text" class="form-control" name="AZ_DIRECCION" value="<?=AZ_DIRECCION?>">
            <label for="shorcode">Shortcode:</label><pre>[Config::AZ_DIRECCION]</pre>
		</div>
        
	</div>
    <div class="col-md-4">
        <div class="form-group">
        	<label for="AZ_ANALYTICS">Código UA Google Analytics:</label>
            <textarea class="form-control" name="AZ_ANALYTICS"><?=AZ_ANALYTICS?></textarea>
            <label for="shorcode">Shortcode:</label><pre>[Config::AZ_ANALYTICS]</pre>
        </div>
        
    </div>
    <div class="col-md-4">
    	<div class="form-group">
        	<label for="AZ_ADWORDS">Código Conversiones Google Adwords:</label>
            <textarea class="form-control" name="AZ_ADWORDS"><?=AZ_ADWORDS?></textarea>
            <label for="shorcode">Shortcode:</label><pre>[Config::AZ_ADWORDS]</pre>
        </div>
    </div>
    <div class="col-md-4">
		<div class="form-group">
			<label for="AZ_REMARKETING">Código de Google Remarketing:</label>
			<textarea class="form-control" name="AZ_REMARKETING"><?=AZ_REMARKETING?></textarea>
            <label for="shorcode">Shortcode:</label><pre>[Config::AZ_REMARKETING]</pre>
		</div>
        
	</div>
    <div class="col-md-3">
		<div class="form-group">
			<label for="THEME_DIR">Directorio de la web</label>
			<input type="text" class="form-control" name="THEME_DIR" value="<?=THEME_DIR?>">
            <label for="shorcode">Shortcode:</label><pre>[Config::THEME_DIR]</pre>
		</div>
        
	</div>
    <div class="col-md-12" style="clear:both">
    	<button type="submit" class="btn btn-success pull-left">Modificar</button>&nbsp;&nbsp;
	</div>
</div><!-- FIN DIV.ROW-->
</form>