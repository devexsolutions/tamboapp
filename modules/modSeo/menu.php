<div class="alert alert-warning alert-dismissable">
  <button type="button" class="close" data-dismiss="alert" aria-hidden="true">&times;</button>
  <strong>Para quitar un elemento del menú, sólo tiene que arrastrarlo de nuevo a la columna de la derecha y desaparecerá del menú.</strong>
</div>

<div class="dd" id="nestable">
    <ol class="dd-list">
        <?php if($objeto->controller->menu) {?>
			<?php foreach($objeto->controller->menu as $elemento){ ?>
            <li class="dd-item" data-id="<?=$elemento->id?>" data-nombre="<?=$elemento->nombre?>" data-seccion="<?=$elemento->id_seccion?>" data-url="<?=$elemento->url?>">
            
                <div class="dd-handle"><?=$elemento->nombre?></div>
                <?php if($elemento->sub){ ?>
                <ol class="dd-list">
                	<?php foreach($elemento->sub as $subelemento) {?>
                    <li class="dd-item" data-id="<?=$subelemento->id?>" data-seccion="<?=$subelemento->id_seccion?>" data-url="<?=$subelemento->url?>">
                        <div class="dd-handle"><?=$subelemento->nombre?></div>
                    </li>
                    <?php }?>
               	</ol>
                <?php }?>
            </li>
            <?php }?> 
        <?php }?>
        
    </ol>
</div>

<script type="text/javascript" src="js/jquery.nestable.js">
</script>
