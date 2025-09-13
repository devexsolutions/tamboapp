<?php 
$anios = $objeto->controller->anios;
$meses = $objeto->controller->meses;
$num_pedidos = $objeto->controller->num_pedidos;
$importes_medios = $objeto->controller->importes_medios;
$importes_total = $objeto->controller->importes_total;
?>
<br>
<h4>Ventas por mes:</h4>
<form method="post" id="form-anos">
    <div class="row">
        <div class="form-group col-md-2">
            <select class="form-control" name="ano" id="ano">
			<?php 
			if (!empty($anios)) {
				foreach ($anios as $item) {
					$selected = $item == $objeto->controller->anio_sel ? 'selected' : '';
					echo "<option value=\"$item\" $selected>$item</option>";
				}
			}
			?>
			</select>
        </div>
    </div>
</form>

<div class="row">
    <div class="col-md-6">
        <canvas id="myChart" width="100%" height="60"></canvas>
    </div>
	<div class="col-md-6">
		<table class="table table-striped table-hover" id="table">
			<thead>
				<tr>
					<th width="5%">#</th>
					<th width="40%">Mes</th>
					<th class="text-right" width="10%">Nº pedidos</th>
					<th class="text-right">Importe medio</th>
					<th class="text-right">Importe total</th>
				</tr>
			</thead>
			<tbody>
			<?php
			$total_num_pedidos = $total_importes_medios = $total_importes_total = 0;
			foreach ($meses as $k => $v) {
				$total_num_pedidos += $num_pedidos[$k];
				$total_importes_medios += $importes_medios[$k];
				$total_importes_total += $importes_total[$k];
			?> 
				<tr>
					<td><?php echo ($k+1); ?></td>
					<td><?php echo $v; ?></td>
					<td class="text-right"><?php echo $num_pedidos[$k]; ?></td>
					<td class="text-right"><?php echo number_format($importes_medios[$k], 2, ',', '.'); ?> €</td>
					<td class="text-right"><?php echo number_format($importes_total[$k], 2, ',', '.'); ?> €</td>
				</tr>	
			<?php }
			?>
			<tr style="background-color:#ff0;font-weight:bold">
				<td>13</td>
				<td>Total</td>
				<td class="text-right"><?php echo $total_num_pedidos; ?></td>
				<td class="text-right"><?php echo number_format($total_importes_medios, 2, ',', '.'); ?> €</td>
				<td class="text-right"><?php echo number_format($total_importes_total, 2, ',', '.'); ?> €</td>
			</tr>
			</tbody>
		</table>
	</div>
</div>

<script src="js/Chart.bundle.min.js"></script>
<script>
    $('#ano').on('change',function(){
        $('#form-anos').submit();
    })
    let ctx = document.getElementById("myChart"),
		label = new Array,
		pedidos = new Array,
		importes = new Array;
		
    <?php 
	foreach ($meses as $item){ ?>
    label.push('<?= $item; ?>');
    <?php }
	foreach ($num_pedidos as $item){ ?>
    pedidos.push('<?= $item; ?>');
    <?php }
	foreach ($importes_medios as $item){ ?>
    importes.push('<?= $item; ?>');
    <?php }
	?>
     var myChart = new Chart(ctx, {
         type: 'bar',
         data: {
             labels: label,
             datasets: [
				 {
					 label: 'Pedidos',
					 data: pedidos,
					 backgroundColor: '#edff68',
				 },
				 {
					 label: 'Importe medio',
					 data: importes,
					 backgroundColor: '#1995dc',
				 }
			 ]
         },
         options: {
             scales: {
                 yAxes: [
					{
						ticks: {
							beginAtZero:true
						}
					}
				]
             }
         }
     });

</script>