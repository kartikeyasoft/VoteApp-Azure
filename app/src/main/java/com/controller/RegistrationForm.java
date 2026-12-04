package com.controller;
import javax.validation.constraints.*;
import lombok.Data;
@Data
public class RegistrationForm {
 @NotBlank @Size(min=2,max=100) private String name;
 @NotBlank @Email @Size(max=190) private String email;
 @NotBlank @Size(min=10,max=72) private String password;
 @NotBlank @Pattern(regexp="^[0-9+ -]{10,15}$",message="Enter a valid phone number (10–15 characters).") private String phone;
}
