package com.controller;
import java.security.Principal;
import javax.validation.Valid;
import org.springframework.stereotype.Controller;
import org.springframework.dao.DataIntegrityViolationException;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import com.model.User;
import com.service.UserService;
@Controller
public class UserController {
 private final UserService users;
 public UserController(UserService users){this.users=users;}
 @GetMapping("/register") public String register(Model model){
  if(!model.containsAttribute("form")) model.addAttribute("form",new RegistrationForm());
  return "register";
 }
 @PostMapping("/createuser") public String createUser(@Valid @ModelAttribute("form") RegistrationForm form,BindingResult result,RedirectAttributes flash){
  if(result.hasErrors()) return "register";
  try{users.register(form.getName(),form.getEmail(),form.getPassword(),form.getPhone());flash.addFlashAttribute("success","Account created. You can now sign in.");return "redirect:/signin";}
  catch(IllegalArgumentException ex){result.rejectValue("email","duplicate",ex.getMessage());return "register";}
  catch(DataIntegrityViolationException ex){result.rejectValue("email","duplicate","An account with this email already exists.");return "register";}
 }
 @GetMapping("/user") public String dashboard(Model model,Principal principal){
  User user=users.getByEmail(principal.getName());user.setPassword(null);model.addAttribute("user",user);return "user/dashboard";
 }
}
