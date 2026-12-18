package eccs.com.modules.pos.orden.query;

import eccs.com.modules.pos.orden.entity.OrdenEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Map;

@Repository
public interface OrdenQuery extends JpaRepository<OrdenEntity, Long> {

    @Query(value = "SELECT * FROM \"pos\".fn_get_validar_numero_orden_corte(:idSucursal)", nativeQuery = true)
    List<Map<String, Object>> getValidarNumeroOrdenCorte(
        @Param("idSucursal") Integer idSucursal
    );
}
