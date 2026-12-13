package hu.targykor.vizsgaremek.validation;

import jakarta.validation.ConstraintValidator;
import jakarta.validation.ConstraintValidatorContext;


public class StrongPasswordValidator implements ConstraintValidator<StrongPassword, String> {

    private int minLength;

    @Override
    public void initialize(StrongPassword annotation) {
        this.minLength = annotation.minLength();
    }

    @Override
    public boolean isValid(String password, ConstraintValidatorContext context) {

        if (password == null) {
            return true;
        }

        boolean vanBetu = false;
        boolean vanSzam = false;
        boolean vanSpecialis = false;

        for (char c : password.toCharArray()) {
            if (Character.isLetter(c)) {
                vanBetu = true;
            } else if (Character.isDigit(c)) {
                vanSzam = true;
            } else if (!Character.isWhitespace(c)) {
                vanSpecialis = true;
            }
        }

        boolean elegHosszu = password.length() >= minLength;
        return elegHosszu && vanBetu && vanSzam && vanSpecialis;

    }
}