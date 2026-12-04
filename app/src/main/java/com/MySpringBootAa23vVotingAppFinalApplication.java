package com;
import org.springframework.boot.*;
import org.springframework.boot.autoconfigure.SpringBootApplication;
import org.springframework.context.annotation.Bean;
import com.service.CandidateService;
@SpringBootApplication
public class MySpringBootAa23vVotingAppFinalApplication {
 public static void main(String[] args){SpringApplication.run(MySpringBootAa23vVotingAppFinalApplication.class,args);}
 @Bean CommandLineRunner seedCandidates(CandidateService candidates){return args->candidates.seedDefaults();}
}
