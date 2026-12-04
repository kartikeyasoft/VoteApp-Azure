package com.service;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import com.model.User;
import com.model.Candidate;
import com.repository.UserRepository;
import com.repository.CandidateRepository;
@Service
public class VotingService {
 private final UserRepository users; private final CandidateRepository candidates;
 public VotingService(UserRepository users,CandidateRepository candidates){this.users=users;this.candidates=candidates;}
 @Transactional
 public void castVote(String email,String candidateName){
  User user=users.findByEmailForUpdate(email).orElseThrow(()->new IllegalArgumentException("User account not found."));
  if(user.getStatus()!=null && !user.getStatus().isBlank()) throw new IllegalStateException("You have already voted.");
  Candidate candidate=candidates.findByCandidate(candidateName).orElseThrow(()->new IllegalArgumentException("Please select a valid candidate."));
  if(candidates.incrementVotes(candidate.getId())!=1) throw new IllegalStateException("Vote could not be recorded.");
  user.setStatus("Voted");
  users.save(user);
 }
}
