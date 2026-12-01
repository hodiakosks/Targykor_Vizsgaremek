package hu.targykor.vizsgaremek.repository;

import hu.targykor.vizsgaremek.model.Category;
import jakarta.persistence.EntityManager;
import jakarta.persistence.ParameterMode;
import jakarta.persistence.StoredProcedureQuery;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Repository;

import java.util.List;
import java.util.Optional;

@Repository
@RequiredArgsConstructor
public class CategoryProcedureRepository {
    private final EntityManager entityManager;

    public Category createCategory(String name) {
        StoredProcedureQuery query = entityManager.createStoredProcedureQuery("createCategory", Category.class);

        query.registerStoredProcedureParameter(1, String.class, ParameterMode.IN);

        query.setParameter(1, name);

        List<Category> result = query.getResultList();
        return result.get(0);
    }

    public List<Category> getAllCategory() {
        StoredProcedureQuery query = entityManager.createStoredProcedureQuery("getAllCategory", Category.class);
        return query.getResultList();
    }

    public Optional<Category> getCategoryById(Integer id) {
        StoredProcedureQuery query = entityManager.createStoredProcedureQuery("getCategoryById", Category.class);
        query.registerStoredProcedureParameter(1, Integer.class, ParameterMode.IN);
        query.setParameter(1, id);

        List<Category> result = query.getResultList();
        return result.stream().findFirst();
    }

    public Optional<Category> updateCategory(Integer id, String name) {
        StoredProcedureQuery query = entityManager.createStoredProcedureQuery("updateCategory", Category.class);

        query.registerStoredProcedureParameter(1, Integer.class, ParameterMode.IN);
        query.registerStoredProcedureParameter(2, String.class, ParameterMode.IN);

        query.setParameter(1, id);
        query.setParameter(2, name);

        List<Category> result = query.getResultList();
        return result.stream().findFirst();
    }

    public void softDeleteCategory(Integer id) {
        StoredProcedureQuery query = entityManager.createStoredProcedureQuery("softDeleteCategory", Category.class);

        query.registerStoredProcedureParameter(1, Integer.class, ParameterMode.IN);
        query.setParameter(1, id);

        query.execute();
    }

    public Optional<Category> getCategoryByName(String name) {
        StoredProcedureQuery query = entityManager.createStoredProcedureQuery("getCategoryByName", Category.class);
        query.registerStoredProcedureParameter(1, String.class, ParameterMode.IN);
        query.setParameter(1, name);

        List<Category> result = query.getResultList();
        return result.stream().findFirst();
    }

    public boolean existsByName(String name) {
        return getCategoryByName(name).isPresent();
    }
}
