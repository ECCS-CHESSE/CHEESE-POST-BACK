package eccs.com.modules.pos.pagos.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class AgregarVentaAlCorteRequestDto {

    @NotNull
    private Integer id_eccs_sucursal;

    @NotNull
    private Long id_venta;

    @NotNull
    private Integer id_empleado;
}
