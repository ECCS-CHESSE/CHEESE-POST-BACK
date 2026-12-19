package eccs.com.modules.pos.catalogoplataformas.query;

import eccs.com.modules.pos.catalogoplataformas.entity.CatalogoPlataformasEntity;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;
import org.springframework.stereotype.Repository;
import org.springframework.transaction.annotation.Transactional;

import java.util.List;
import java.util.Map;

@Repository
public interface CatalogoPlataformasQuery extends JpaRepository<CatalogoPlataformasEntity, Long> {

    @Query(value = "SELECT * FROM \"pos\".fn_get_data_catalogo_plataformas(:idSucursal)", nativeQuery = true)
    List<Map<String, Object>> getCatalogoPlataformas(@Param("idSucursal") Integer idSucursal);

    // @Transactional: sin esto Spring Data ejecuta la consulta en una transacción de solo lectura
    // (heredada de SimpleJpaRepository) y el UPDATE de la función no se guarda. Mismo patrón que PagosQuery.
    @Transactional
    @Query(value = "SELECT * FROM \"pos\".fn_update_tipo_pedido_imagen(:idTipoPedido, :idSucursal, :imagen)", nativeQuery = true)
    List<Map<String, Object>> updateTipoPedidoImagen(
        @Param("idTipoPedido") Integer idTipoPedido,
        @Param("idSucursal") Integer idSucursal,
        @Param("imagen") String imagen
    );
}
