package eccs.com.modules.pos.preventa.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class UpdateCodigoPedidoRequestDto {
    @NotNull
    private Integer id_venta;

    private String codigo_pedido_plataforma;

    private String nombre_cliente_plataforma;

    private Long cliente_telefono_plataforma;
}
