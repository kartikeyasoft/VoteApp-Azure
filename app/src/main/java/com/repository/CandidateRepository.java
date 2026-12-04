package com.repository;
import java.util.Optional;
import org.springframework.data.jpa.repository.*;
import org.springframework.data.repository.query.Param;
import com.model.Candidate;
public interface CandidateRepository extends JpaRepository<Candidate,Integer> {
 Optional<Candidate> findByCandidate(String candidate);
 @Modifying
 @Query("update Candidate c set c.votes=c.votes+1 where c.id=:id")
 int incrementVotes(@Param("id") Integer id);
}
