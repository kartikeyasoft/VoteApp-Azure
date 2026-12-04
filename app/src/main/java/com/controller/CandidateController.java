package com.controller;
import java.security.Principal;
import org.springframework.stereotype.Controller;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import com.service.VotingService;
@Controller
public class CandidateController {
 private final VotingService voting;
 public CandidateController(VotingService voting){this.voting=voting;}
 @PostMapping("/addcandidate") public String addCandidate(@RequestParam("candidate") String candidate,Principal principal,RedirectAttributes flash){
  try{voting.castVote(principal.getName(),candidate);flash.addFlashAttribute("success","Your vote has been recorded. Thank you!");}
  catch(IllegalStateException|IllegalArgumentException ex){flash.addFlashAttribute("error",ex.getMessage());}
  return "redirect:/user";
 }
}
