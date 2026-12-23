package eccs.com.modules.pos.ordenproduccion.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class OrdenPrecioTamanoRequestDto {
    @NotNull
    private Integer id_sucursal;
    @NotNull
    private Integer id_venta;
    @NotNull
    private Integer id_equivalencia;
}
