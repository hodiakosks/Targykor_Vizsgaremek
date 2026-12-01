package hu.targykor.vizsgaremek.service;

import hu.targykor.vizsgaremek.dto.request.CreateCategoryRequest;
import hu.targykor.vizsgaremek.dto.request.UpdateCategoryRequest;
import hu.targykor.vizsgaremek.dto.response.CategoryResponse;
import hu.targykor.vizsgaremek.exception.NameAlreadyExistsException;
import hu.targykor.vizsgaremek.exception.ResourceNotFoundException;
import hu.targykor.vizsgaremek.model.Category;
import hu.targykor.vizsgaremek.repository.CategoryProcedureRepository;
import jakarta.transaction.Transactional;
import lombok.RequiredArgsConstructor;
import org.springframework.stereotype.Service;

import java.util.List;

@Service
@RequiredArgsConstructor
public class CategoryService {

    private final CategoryProcedureRepository categoryProcedureRepository;

    private CategoryResponse toResponseDto(Category category){
        return CategoryResponse.builder()
                .id(category.getId())
                .name(category.getName())
                .createdAt(category.getCreatedAt())
                .updatedAt(category.getUpdatedAt())
                .build();
    }

    @Transactional
    public CategoryResponse createCategory(CreateCategoryRequest request) {
        if(categoryProcedureRepository.existsByName(request.getName())) {
            throw new NameAlreadyExistsException("Ez a kategória név már foglalt: " + request.getName());
        }
        Category saved= categoryProcedureRepository.createCategory(request.getName());

        return toResponseDto(saved);
    }

    public List<CategoryResponse> getAllCategory(){
        return categoryProcedureRepository.getAllCategory().stream()
                .map(this::toResponseDto)
                .toList();
    }

    public CategoryResponse getCategoryById(Integer id){
        Category category = categoryProcedureRepository.getCategoryById(id)
                .orElseThrow(()->new ResourceNotFoundException("Nincs ilyen kategória: "+id));
        return toResponseDto(category);
    }

    @Transactional
    public CategoryResponse updateCategory(Integer id, UpdateCategoryRequest request){
        Category category = categoryProcedureRepository.getCategoryById(id)
                .orElseThrow(()->new ResourceNotFoundException("Nincs ilyen kategória: "+id));
        if (!category.getName().equals(request.getName())&& categoryProcedureRepository.existsByName(request.getName())) {
            throw new NameAlreadyExistsException("Ez a kategória név már foglalt: " + request.getName());
        }
        Category saved= categoryProcedureRepository.updateCategory(
                id,
                request.getName())
                .orElseThrow(()->new ResourceNotFoundException("Nincs ilyen kategória: "+id));
        return toResponseDto(saved);
    }

    @Transactional
    public void softDeleteCategory(Integer id){
        Category category = categoryProcedureRepository.getCategoryById(id)
                .orElseThrow(()->new ResourceNotFoundException("Nincs ilyen kategória: "+id));
        categoryProcedureRepository.softDeleteCategory(id);
    }

}
