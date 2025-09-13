<?php
$form_action = $objeto->controller->form_action;
$center_title = $objeto->controller->center_title;
$seccion = $objeto->controller->seccion;
$btn_title = $objeto->controller->btn_title;
?>

<form name="newProyect" id="newProyect" role="form" action="<?=$form_action?>" method="post" enctype="multipart/form-data">
    <div class="row">
        <div class="col-md-12">
            <div class="panel panel-primary">
                <div class="panel-heading">
                    <h3 class="panel-title hidden-xs"><?=$center_title?></h3>
                    <?php include 'templates/lang.php';?>
                    <div class="pull-right">
                        <!-- Tabs -->
                        <ul class="nav panel-tabs">
                            <li class="active" id="previsualizacion"><a href="#tab1" data-toggle="tab">General</a></li>
                            <li><a href="#tab2" data-toggle="tab">SEO</a></li>
                            <li><a href="#tab3" data-toggle="tab">Geolocalización</a></li>
                        </ul>
                    </div>
                </div>
                <div class="panel-body">
                    <div class="tab-content">
                        <div class="tab-pane active" id="tab1">
                            <div class="form-group col-md-8">
                                <input type="hidden" name="id" id="id" value="<?=$seccion->id?>">
                                <input type="hidden" name="id_lang" id="id_lang" value="<?=$seccion->id_lang?>">
                                <label for="nombre">Nombre para el menú:</label>
                                <input type="text" name="nombre" id="nombre" class="form-control" value="<?=$seccion->nombre?>">								
                            </div>
                            <div class="row">
                                <div class="col-md-2">
                                    <div class="form-group">
                                        <label>Es una landing page</label>
                                        <input type="checkbox" class="switch toggle-landing" data-input="crear-landing" <?php if($seo->parrafo) echo 'checked'?> data-size="large" data-on-text="SÍ" data-off-text="NO"> 
                                        <input type="hidden" name="crear-landing">
                                    </div>
                                </div>
                                <?php if(defined("AZ_LOGIN_ALLOWED") && AZ_LOGIN_ALLOWED == 1){ ?>
                                <div class="col-md-2">
                                    <div class="form-group">
                                        <label>Es una sección privada</label>
                                        <input type="checkbox" class="switch" data-input="privada" <?php if($seo->privada == 1) echo 'checked'?> data-size="large" data-on-text="SÍ" data-off-text="NO"> 
                                        <input type="hidden" name="privada">
                                    </div>
                                </div>
                                <?php }?>
                            </div>    
                            <div id="landing" style="display:none;">
                                <?php /*<div class="form-group col-md-12">
                                        <a class="btn btn-info pull-right" id="code-switcher">Cambiar a HTML</a>
                                    </div>
    								*/ ?>
                                <div class="form-group" id="content-tinymce">
                                    <label for="parrafo">Contenido de la landing:</label>
                                    <textarea rows="3" name="parrafo" id="parrafo" class="tinymce" style="height:200px"><?=$seccion->parrafo?></textarea>
                                    <input type="hidden" name="plantilla" id="plantilla">
                                </div>
                                <div class="form-group" id="content-codemirror" style="display:none">
                                    <label for="contenido">Contenido</label>
                                    <textarea name="contenido" id="codemirror"></textarea>
                                </div>
                            </div>
                            <?php if(isset($_GET[ 'id'])){ ?>
                            <div class="form-group">
                                <label for="url">Plantilla:</label>
                                <input type="text" name="plantilla" id="plantilla" disabled class="form-control" value="<?=$seccion->plantilla?>">
                            </div>
                            <?php }?>

                        </div>
                        <div class="tab-pane" id="tab2">
                            <div class=" col-md-6">
                                <div class="form-group">
                                    <label for="h1">H1:</label>
                                    <input type="text" name="h1" id="h1" class="form-control" value="<?=$seccion->h1?>">
                                </div>
                            </div>
                            <div class=" col-md-6">
                                <div class="form-group">
                                    <label for="h2">H2:</label>
                                    <input type="text" name="h2" id="h2" class="form-control" value="<?=$seccion->h2?>">
                                </div>
                            </div>

                            <hr>
                            <div class="form-group">
                                <label for="meta_titulo">Meta Titulo (Obligatorio):</label>
                                <input type="text" name="meta_titulo" id="meta_titulo" class="form-control" value="<?=$seccion->meta_titulo?>">
                                <pre class="counter"><span id="counter1"></span> / 60</pre> 
                                <p style="display: inline;">caracteres. El máximo recomendado es de 60 para la mayoría de buscadores.</p>
                            </div>
                            <div class="form-group">
                                <label for="meta_desc">Meta Descripcion:</label>
                                <textarea class="form-control" rows="2" name="meta_desc" id="meta_desc"><?=$seccion->meta_desc?></textarea>
                                <pre class="counter"><span id="counter2"></span> / 160</pre> 
                                <p style="display: inline;">caracteres. El máximo recomendado es de 160 para la mayoría de buscadores.</p>
                            </div>
                            <div class="form-group">
                                <label for="meta_keys">Meta Keywords:</label>
                                <input type="text" name="meta_keys" id="meta_keys" class="form-control" value="<?=$seccion->meta_keys?>">
                            </div>
                            <div class="form-group">
                                <label for="meta_robots">Indexar para buscadores:</label>
                                <div class="radio">
                                    <label>
                                        <input type="radio" name="meta_robots" id="optionsRadios1" value="INDEX, FOLLOW" <?php if($seccion->meta_robots == 'INDEX, FOLLOW'){?> checked <?php } ?> >
                                        Sí
                                    </label>
                                </div>
                                <div class="radio">
                                    <label>
                                        <input type="radio" name="meta_robots" id="optionsRadios2" value="NOINDEX, NOFOLLOW" <?php if($seccion->meta_robots == 'NOINDEX, NOFOLLOW'){?> checked <?php } ?>>
                                        No
                                    </label>
                                </div>
                            </div>
                            <?php if(in_array($seccion->id, array(10,11,12))){ ?>
                            <div class="alert alert-warning">
                                ¡¡ATENCIÓN!! Para el correcto funcionamiento de la aplicación, la url de esta sección debe acabar con la barra quebrada <strong>/</strong> en vez de con <strong>.html</strong>
                            </div>
                            <?php }?>
                            <div class="form-group">
                                <label for="url">url Amigable:</label>
                                <input type="text" name="url" id="url" class="form-control" value="<?=$seccion->url?>">
                            </div>
                        </div>
                        <div class="tab-pane" id="tab3">
                            <div class="form-group col-md-3">
                                <label for="meta_lat">Latitud:</label>
                                <input type="text" name="meta_lat" id="meta_lat" class="form-control" value="<?=$seccion->meta_lat?>">
                            </div>
                            <div class="form-group col-md-3">
                                <label for="meta_lng">Longitud:</label>
                                <input type="text" name="meta_lng" id="meta_lng" class="form-control" value="<?=$seccion->meta_lng?>">
                            </div>
                            <div class="form-group col-md-3">
                                <label for="meta_situacion">Situacion:</label>
                                <input type="text" name="meta_situacion" id="meta_situacion" class="form-control" placeholder="Localidad, Provincia, País" value="<?=$seccion->meta_situacion?>">
                            </div>
                            <div class="form-group col-md-3">
                                <label for="meta_region">Region:</label>
                                <input type="text" name="meta_region" id="meta_region" class="form-control" value="<?=$seccion->meta_region?>">
                            </div>

                            <div class="col-md-12">
                                <h2>Buscar en el mapa:</h2>
                                <input id="pac-input" name="localizacion" class="form-control" type="text" placeholder="Introduce una localizaci&oacute;n" value="<?=$seccion->localizacion?>">
                                <div id="map-canvas" style="height:300px; width:100%" class="margin-bottom-30"></div>
                            </div>
                        </div>
                    </div>
                </div>
            </div>
        </div>
    </div>



    <div class="col-lg-12" style="clear:both">
        <button type="submit" class="btn btn-success pull-left">
            <?=$btn_title?></button>&nbsp;&nbsp;
    </div>
</form>


<script>


    $(document).ready(function (e) {
        Tools.InitForm();
        var settings = {
            'selector': 'textarea.tinymce',
            'tipo': 'seo',
            'root': '<?=_ROOT_?>',
            'theme_dir': '<?=_ROOT_.THEME_DIR?>',
            'codemirror_selector': 'codemirror',
        };
        Tinymce.init(settings);

        //Tools.CodeEditor();

        $('a[href="#tab3"]').on('shown.bs.tab', function (e) {
            var settings = {
                'gplaces': true,
                'gmap_lat': '<?=$seccion->meta_lat?>',
                'gmap_lng': '<?=$seccion->meta_lng?>'
            };
            Tools.GoogleMaps(settings);
        })


        //según cambiemos el nombre, modificamos también tanto el h1 como el metatítulo
        $('input[name=nombre]').on('keyup change', function(e) {
            $('input[name=h1]').val($(this).val());
            $('input[name=meta_titulo]').val($(this).val());
            <?php if(!isset($_GET['id'])) { ?>
            //parseamos la url según el meta título
            $('input[name=url]').val(normalize($(this).val())+'.html');

            <?php }?>
        });

        <?php if(!isset($_GET['id'])) { ?>
        //parseamos la url según el meta título
        $('input[name=meta_titulo]').on('keyup change', function(e) {
            $('input[name=url]').val(normalize($(this).val())+'.html');
        });

        <?php }?>
        //muestra u oculta el contenido de la landing
        $('input.toggle-landing').on('switchChange.bootstrapSwitch', function(event, state) {
            $('#landing').toggle('fast');
        });


        <?php if($seccion->parrafo){ ?>
        $('input.switch').bootstrapSwitch('toggleState', true, true);
        <?php }?>

        $('#meta_titulo').simplyCountable({
            counter: '#counter1',
            countType: 'characters',
            maxCount: 60,
            countDirection: 'up'
        });
        $('#meta_desc').simplyCountable({
            counter: '#counter2',
            countType: 'characters',
            maxCount: 160,
            countDirection: 'up'
        });



        $('#code-switcher').click(function (e) {

            if ($('#content-codemirror').css('display') == 'none') {
                $('#content-tinymce').css('display', 'none');
                $('#content-codemirror').css('display', 'block');
                var editor = CodeMirror.fromTextArea(document.getElementById(settings.codemirror_selector), {
                    lineNumbers: true,
                    lineWrapping: true,
                    mode: "text/html"
                });
                editor.getDoc().setValue($('#parrafo').val());
                var charWidth = editor.defaultCharWidth(), basePadding = 4;
                editor.on("renderLine", function(cm, line, elt) {
                    var off = CodeMirror.countColumn(line.text, null, cm.getOption("tabSize")) * charWidth;
                    elt.style.textIndent = "-" + off + "px";
                    elt.style.paddingLeft = (basePadding + off) + "px";
                });
                editor.refresh();
                var totalLines = editor.lineCount();
                var totalChars = editor.getValue().length;
                var firstLineNumber = editor.getOption('firstLineNumber');
                editor.autoFormatRange(
                    {line:firstLineNumber, ch:0}, 
                    {line:totalLines - 1 + firstLineNumber, ch:totalChars}
                );
                $(this).html("").html("Cambiar a texto");
            } else {
                $(this).html("").html("Cambiar a HTML");
                $('#content-codemirror').css('display', 'none');
                $('#content-tinymce').css('display', 'block');
                $('#parrafo').val(editor.getDoc().getValue());
                $('#parrafo_ifr').contents().find('body').html(editor.getDoc().getValue());
            }

        });

    });

    function autoFormat() {
        var totalLines = editor.lineCount();
        var totalChars = editor.getTextArea().value.length;
        editor.autoFormatRange({line:0, ch:0}, {line:totalLines, ch:totalChars});
    }


    var normalize = (function() {
        var from = "ÃÀÁÄÂÈÉËÊÌÍÏÎÒÓÖÔÙÚÜÛãàáäâèéëêìíïîòóöôùúüûÑñÇç",
            to   = "AAAAAEEEEIIIIOOOOUUUUaaaaaeeeeiiiioooouuuunncc",
            mapping = {};

        for(var i = 0, j = from.length; i < j; i++ )
            mapping[ from.charAt( i ) ] = to.charAt( i );

        return function( str ) {
            var ret = [];
            for( var i = 0, j = str.length; i < j; i++ ) {
                var c = str.charAt( i );
                if( mapping.hasOwnProperty( str.charAt( i ) ) )
                    ret.push( mapping[ c ] );
                else
                    ret.push( c );
            }
            return ret.join( '' ).replace( /[^-A-Za-z0-9]+/g, '-' ).toLowerCase();
        }

    })();

    //setup before functions
    var typingTimer;                //timer identifier
    var doneTypingInterval = 5000;  //time in ms, 5 second for example

    //on keyup, start the countdown
    $('#parrafo').keyup(function(){
        console.log($(this).val());
        clearTimeout(typingTimer);
        typingTimer = setTimeout(doneTyping, doneTypingInterval);
    });

    //on keydown, clear the countdown 
    $('#parrafo').keydown(function(){
        clearTimeout(typingTimer);
    });

    //user is "finished typing," do something
    function doneTyping () {
        console.log('parado de escribir');
    }

</script>
