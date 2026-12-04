-- Review against your live schema before running. Existing table names are preserved:
-- User -> `user`; Candidate -> `candidate`.
-- Back up the database before applying this migration.
ALTER TABLE `user`
  MODIFY COLUMN `phone` VARCHAR(15) NULL,
  MODIFY COLUMN `password` VARCHAR(100) NOT NULL,
  MODIFY COLUMN `email` VARCHAR(190) NOT NULL,
  MODIFY COLUMN `name` VARCHAR(100) NOT NULL;

-- Ensure role values are explicit. Existing administrator rows must remain ROLE_ADMIN.
UPDATE `user` SET `role`='ROLE_NORMAL'
 WHERE `role` IS NULL OR `role`='';
UPDATE `user` SET `status`=NULL
 WHERE `status`='' OR `status`='Not Voted';

ALTER TABLE `candidate`
  MODIFY COLUMN `candidate` VARCHAR(100) NOT NULL,
  MODIFY COLUMN `votes` INT NOT NULL DEFAULT 0;

-- Candidate names must be unique; inspect duplicates before adding this constraint.
-- If a unique index already exists, skip this statement.
-- ALTER TABLE `candidate` ADD CONSTRAINT uk_candidate_name UNIQUE (`candidate`);
