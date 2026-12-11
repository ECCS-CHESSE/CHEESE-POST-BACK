package eccs.com.modules.pos.preventa.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class PreventaRequestDto {
    @NotNull private Integer id_sucursal;
    @NotNull private Integer id_tipo_pedido;
    @NotNull private Integer id_producto;
}
