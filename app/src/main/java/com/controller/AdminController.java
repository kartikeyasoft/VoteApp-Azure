package com.controller;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import com.service.CandidateService;
@Controller
public class AdminController {
 private final CandidateService candidates;
 public AdminController(CandidateService candidates){this.candidates=candidates;}
 @GetMapping("/admin") public String dashboard(Model model){
  model.addAttribute("candidates",candidates.getAll());
  model.addAttribute("totalVotes",candidates.getAll().stream().mapToInt(c->c.getVotes()).sum());
  return "admin/dashboard";
 }
}
