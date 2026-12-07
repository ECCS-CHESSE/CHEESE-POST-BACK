package eccs.com.modules.controlventas.comprobanteventa.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class AgregarProductoRequestDto {
    
    @NotNull private Integer id_producto;
    @NotNull private Integer id_sucursal;
    @NotNull private Integer id_venta;
    @NotNull private Integer id_empleado;
    @NotNull private Double precio;
    @NotNull private String tamano;
    @NotNull private String producto_descripcion;
    @NotNull private Integer id_precio;
}
