package eccs.com.modules.pos.cancelaciones.dto;

import jakarta.validation.constraints.NotNull;
import lombok.Data;

@Data
public class AuthRequestDTO {
    
    @NotNull
    private String usuario;

    @NotNull
    private String pass;

    private Integer id;

}
