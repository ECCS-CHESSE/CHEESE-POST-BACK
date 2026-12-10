package eccs.com.modules.pos.pagos.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class CuponValidarRequestDto {

    @NotBlank
    private String codigo;

    @NotNull
    private Integer id_sucursal;

    @NotNull
    private Long id_venta;

    @NotNull
    private Integer id_empleado;

}
