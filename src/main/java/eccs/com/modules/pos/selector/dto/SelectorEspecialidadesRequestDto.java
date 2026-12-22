package eccs.com.modules.pos.selector.dto;

import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class SelectorEspecialidadesRequestDto {

    @NotNull private Integer id_producto;
    @NotNull private Integer id_sucursal;
    @NotNull private Integer id_venta;
    @NotNull private Integer id_empleado;
    @NotNull private Double precio;
    @NotBlank private String tamano;
    @NotBlank private String producto_descripcion;
    @NotNull private Long id_precio;
}
