drop database if exists studentdb;
create database studentdb;
use studentdb;

create table department (
  deptid char(5) primary key,
  deptname varchar(50) not null
);

create table student (
  studentid char(6) primary key,
  fullname varchar(50),
  gender varchar(10),
  birthdate date,
  deptid char(5),
  foreign key (deptid) references department(deptid)
);

create table course (
  courseid char(6) primary key,
  coursename varchar(50),
  credits int
);

create table enrollment (
  studentid char(6),
  courseid char(6),
  score float,
  primary key (studentid, courseid),
  foreign key (studentid) references student(studentid),
  foreign key (courseid) references course(courseid)
);

insert into department values
('IT','Information Technology'),
('BA','Business Administration'),
('ACC','Accounting');

insert into student values
('S00001','Nguyen An','Male','2003-05-10','IT'),
('S00002','Tran Binh','Male','2003-06-15','IT'),
('S00003','Le Hoa','Female','2003-08-20','BA'),
('S00004','Pham Minh','Male','2002-12-12','ACC'),
('S00005','Vo Lan','Female','2003-03-01','IT'),
('S00006','Do Hung','Male','2002-11-11','BA'),
('S00007','Nguyen Mai','Female','2003-07-07','ACC'),
('S00008','Tran Phuc','Male','2003-09-09','IT');

insert into course values
('C00001','Database Systems',3),
('C00002','C Programming',3),
('C00003','Microeconomics',2),
('C00004','Financial Accounting',3);

insert into enrollment values
('S00001','C00001',8.5),
('S00001','C00002',7.0),
('S00002','C00001',6.5),
('S00003','C00003',7.5),
('S00004','C00004',8.0),
('S00005','C00001',9.0),
('S00006','C00003',6.0),
('S00007','C00004',7.0),
('S00008','C00001',5.5),
('S00008','C00002',6.5);

use studentdb;

-- Phan A
-- Cau 1
create or replace view view_studentbasic as
select s.studentid, s.fullname, d.deptname
from student s
join department d on d.deptid = s.deptid;

select * from view_studentbasic;

-- Cau 2
create index idx_student_fullname on student(fullname);

-- Cau 3
drop procedure if exists getstudentsit
delimiter //
create procedure getstudentsit()
begin
	select s.studentid , s.fullname , s.deptname
    from student s
	join department d on d.deptid = s.deptid
	where d.deptname = 'information technology';
end//
delimiter ;

call getstudentsit();


-- Phan B
-- Cau 4a
create or replace view view_studentcountbydept as
select d.deptname, count(s.studentid) totalstudents
from department d
left join student s on s.deptid = d.deptid
group by d.deptid, d.deptname;

-- Cau 4b
select *
from view_studentcountbydept
order by totalstudents desc
limit 1;

-- Cau 5a
drop procedure if exists gettopscorestudent;
delimiter //
create procedure gettopscorestudent(in p_courseid char(6))
begin
  select s.studentid, s.fullname, e.courseid, c.coursename, e.score
  from enrollment e
  join student s on s.studentid = e.studentid
  join course c on c.courseid = e.courseid
  where e.courseid = p_courseid
    and e.score = (select max(score) from enrollment where courseid = p_courseid);
end//
delimiter ;

-- Cau 5b
call gettopscorestudent('c00001');	

-- Phan C
-- Cau 6a
create or replace view view_it_enrollment_db as
select e.studentid, e.courseid, e.score
from enrollment e
join student s on s.studentid = e.studentid
where s.deptid = 'it' and e.courseid = 'c00001'
with check option;
