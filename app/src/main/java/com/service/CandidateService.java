package com.service;
import java.util.List;
import org.springframework.stereotype.Service;
import com.model.Candidate;
import com.repository.CandidateRepository;
@Service
public class CandidateService {
 private final CandidateRepository candidates;
 public CandidateService(CandidateRepository candidates){this.candidates=candidates;}
 public List<Candidate> getAll(){return candidates.findAll();}
 public int getVotes(String name){return candidates.findByCandidate(name).map(Candidate::getVotes).orElse(0);}
 public void seedDefaults(){
  String[] names={"candidate1","candidate2","candidate3","candidate4"};
  for(String name:names) if(!candidates.findByCandidate(name).isPresent()){
   Candidate c=new Candidate(); c.setCandidate(name); c.setVotes(0); candidates.save(c);
  }
 }
}
