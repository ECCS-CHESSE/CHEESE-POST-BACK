package eccs.com.modules.pos.promociones.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class InsertarPromocionVentaRequestDto {

    @NotNull private Integer id_sucursal;
    @NotNull private Integer id_venta;
    @NotNull private Integer id_promocion;
    @NotNull private Integer id_empleado;
}
